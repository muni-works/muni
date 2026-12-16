//! Muni torc smoke test: read loon2vcad on stdin, write a checked native board.
//! Keep the Loon-defined copper and use the real router for remaining nets.
use serde_json::{json, Value};
use std::collections::BTreeSet;
use vcad_ecad_pcb::drc::{check_drc, net_copper_islands, net_islands, DrcRuleType};
use vcad_ecad_pcb::router::auto::{route_all_with_opts, RouteOptions};
use vcad_ir::ecad::{CopperSource, Pcb, PcbLayer, Trace, ViaType};

fn check_trunks(board: &Pcb) {
    let mut thick = board.clone();
    thick.traces.retain(|t| t.width >= 0.70);
    assert!(thick.zones.is_empty());
    for (net, terminals) in [
        ("VBUS48", "J4.1 J5.1 C30.1 C31.1 Q1.5 Q3.5 Q5.5"),
        ("GND", "J4.2 J5.2 C30.2 C31.2 R20.2 R21.2 R22.2"),
        ("U", "J1.1 Q1.1 Q1.2 Q1.3 Q2.5"),
        ("V", "J2.1 Q3.1 Q3.2 Q3.3 Q4.5"),
        ("W", "J3.1 Q5.1 Q5.2 Q5.3 Q6.5"),
        ("SA", "Q2.1 Q2.2 Q2.3 R20.1"),
        ("SB", "Q4.1 Q4.2 Q4.3 R21.1"),
        ("SC", "Q6.1 Q6.2 Q6.3 R22.1"),
    ] {
        let joined = net_copper_islands(&thick, net).iter().any(|island| {
            let ids: BTreeSet<_> = island
                .pads
                .iter()
                .map(|p| format!("{}.{}", p.reference, p.number))
                .collect();
            terminals.split_whitespace().all(|s| ids.contains(s))
        });
        assert!(joined, "{net}: missing wide copper between {terminals}");
    }
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut doc: Value = serde_json::from_reader(std::io::stdin())?;
    let mut board: Pcb = serde_json::from_value(doc["pcb"].take())?;
    assert_eq!(board.footprints.len(), 64);
    assert_eq!(board.outline.cutouts.len(), 4);
    assert_eq!(board.stackup.layers.len(), 4);
    assert_eq!(board.nets.len(), 55);
    for issue in check_drc(&board)
        .iter()
        .filter(|i| !format!("{:?}", i.rule).contains("nconnected"))
        .take(12)
    {
        eprintln!(
            "pre {:?} {:?} {}",
            issue.position, issue.rule, issue.message
        );
    }
    board.rules.min_annular_ring = 0.14;
    for (l, gap) in board
        .stackup
        .layers
        .iter_mut()
        .zip([Some(0.2), Some(1.06), Some(0.2), None])
    {
        l.dielectric_thickness = gap;
        l.dielectric_er = gap.map(|_| 4.3);
        l.material = gap.map(|_| "FR4".into());
    }
    for v in &mut board.vias {
        assert_eq!((v.start_layer, v.end_layer), (PcbLayer::FCu, PcbLayer::BCu));
        v.via_type = Some(ViaType::Through);
    }
    let names: Vec<_> = board.nets.iter().map(|n| n.name.clone()).collect();
    for n in &names {
        let specified: BTreeSet<_> = doc["schematic"]["nets"][n]
            .as_array()
            .unwrap()
            .iter()
            .map(|v| v.as_str().unwrap().to_owned())
            .collect();
        let actual: BTreeSet<_> = board
            .footprints
            .iter()
            .flat_map(|f| {
                f.pads
                    .iter()
                    .filter(|p| p.net.as_ref() == Some(n))
                    .map(|p| format!("{}.{}", f.reference, p.number))
            })
            .collect();
        assert_eq!(specified, actual, "{n}: schematic disagrees with pads");
    }
    let rip: Vec<String> = std::env::args().skip(1).collect();
    for n in &rip {
        assert!(names.contains(n), "unknown net {n}");
    }
    board.traces.retain(|t| !rip.contains(&t.net));
    board.vias.retain(|v| !rip.contains(&v.net));
    let before = net_islands(&board, &names);
    let missing: Vec<_> = names.iter().filter(|n| before[*n] != 1).cloned().collect();
    if !missing.is_empty() {
        let mut opts = RouteOptions {
            through_vias_only: true,
            fast: true,
            effort: 0.25,
            ..Default::default()
        };
        opts.pour_policy.enabled = false;
        let result = route_all_with_opts(
            &board,
            board.rules.default_rules.trace_width,
            &missing,
            &opts,
        );
        eprintln!(
            "Rust router: {} open before pass, {} segments + {} vias, incomplete: {:?}",
            missing.len(),
            result.traces.len(),
            result.vias.len(),
            result.unrouted_nets
        );
        assert!(result.zones.is_empty());
        let source = Some(CopperSource::Autoroute);
        for v in &result.vias {
            let via = v.to_board_via(&board, source);
            assert_eq!(
                (via.start_layer, via.end_layer),
                (PcbLayer::FCu, PcbLayer::BCu)
            );
            board.vias.push(via);
        }
        board
            .traces
            .extend(result.traces.into_iter().map(|t| Trace {
                net: t.net,
                start: t.start,
                end: t.end,
                width: t.width,
                layer: t.layer,
                source,
            }));
    }
    // Standalone KiCad derives via_min_size from the smallest class.
    // torc has one fixed 0.55 mm floor and no microvias.
    assert!(board.rules.default_rules.via_diameter >= 0.55);
    assert!(board.vias.iter().all(|v| v.diameter >= 0.55));
    use vcad_ecad_pcb::drc::{prune_redundant_copper, single_layer_vias};
    for i in single_layer_vias(&board) {
        eprintln!(
            "Single layer: {} {:?}",
            board.vias[i].net, board.vias[i].position
        );
    }
    let removed = prune_redundant_copper(&mut board, |v| v.diameter <= 0.55);
    eprintln!(
        "Removed {:?} (contained traces, vias); remaining {:?}",
        removed,
        single_layer_vias(&board)
    );
    for f in &mut board.footprints {
        if f.properties.contains_key("ref_layer") {
            if !f.front {
                f.properties.insert("ref_layer".into(), "B.Fab".into());
            }
            continue;
        }
        let offset = match f.reference.as_str() {
            "U1" => "0 -4.6",
            "U2" => "-5.7 3.9",
            "U3" => "0 -2.6",
            "U4" => "0 -1.95",
            "U5" => "3.2 0",
            "D1" => "0 -1.4",
            "D2" | "D3" => "0 -1.6",
            "U6" => "0 -2.1",
            "Q1" | "Q3" | "Q5" => "0 3.55",
            "Q4" => "3 -5.8",
            "Q2" | "Q6" => "3.9 -2.1",
            "J1" | "J2" | "J3" => "0 -2.4",
            "J4" | "J5" => "0 -3.1",
            "J6" => "0 -1.6",
            "J7" => "0 1.55",
            _ => continue,
        };
        let (x, y) = offset.split_once(' ').unwrap();
        f.properties.insert(
            "ref_at".into(),
            format!("{x} {}", -y.parse::<f64>().unwrap()),
        );
    }
    // Keep all diameters. Move the GND banks as groups, then nudge individual
    // holes only inside the existing copper. Reject changes that break DRC.
    for v in &mut board.vias {
        if v.net == "GND" && (v.position.x == 16.6 || v.position.x == 42.1) && v.drill == 0.35 {
            v.position.x += if v.position.y == 24.95 || v.position.y == 23.35 {
                -0.155
            } else {
                0.155
            };
        }
    }
    let dist = |a: vcad_ir::Vec2, b: vcad_ir::Vec2| (a.x - b.x).hypot(a.y - b.y);
    for i in 0..board.vias.len() {
        for j in 0..i {
            let (a, b) = (&board.vias[i], &board.vias[j]);
            let d = dist(a.position, b.position);
            let delta = 0.502 + (a.drill + b.drill) * 0.5 - d;
            if delta <= 0. {
                continue;
            }
            'attempt: for frac in [0.5, 1., 0.] {
                for angle in [0_f64, 0.4, -0.4, 0.9, -0.9] {
                    let (dx, dy) = (
                        (a.position.x - b.position.x) / d,
                        (a.position.y - b.position.y) / d,
                    );
                    let mut trial = board.clone();
                    for (k, f) in [(i, frac), (j, frac - 1.)] {
                        let v = &mut trial.vias[k];
                        v.position.x += delta * f * (dx - dy * angle.tan());
                        v.position.y += delta * f * (dy + dx * angle.tan());
                    }
                    if check_drc(&trial).is_empty() {
                        eprintln!("Drill spacing: {i}/{j} +{delta:.4} mm");
                        board = trial;
                        break 'attempt;
                    }
                }
            }
        }
    }
    let issues = check_drc(&board);
    for v in issues.iter().take(20) {
        eprintln!("{:?}: {:?} {}", v.position, v.rule, v.message);
    }
    let islands = net_islands(&board, &names);
    let open: Vec<_> = names.iter().filter(|n| islands[*n] != 1).collect();
    eprintln!(
        "{} parts; {} nets; {} segments; {} vias; {} DRC issues; split/absent: {:?}",
        board.footprints.len(),
        names.len(),
        board.traces.len(),
        board.vias.len(),
        issues.len(),
        open
    );
    if !issues.is_empty() || !open.is_empty() {
        return Err("not writing a failed board".into());
    }
    check_trunks(&board);
    eprintln!("All eight trunk checks pass without traces under 0.70 mm; not a current rating.");
    // Negative control: the first J4 escape clipped the lower-left mounting cutout.
    // Old DRC accepted it because both segment ends were clear of the outline.
    let mut bad = board.clone();
    bad.traces.push(Trace {
        start: vcad_ir::Vec2::new(17.55, 50.0),
        end: vcad_ir::Vec2::new(8.4, 40.85),
        layer: PcbLayer::In2Cu,
        width: 2.5,
        net: "VBUS48".into(),
        source: Some(CopperSource::Manual),
    });
    assert!(
        check_drc(&bad)
            .iter()
            .any(|v| { v.rule == DrcRuleType::EdgeClearance && v.message.contains("VBUS48") }),
        "DRC failed to catch the original J4 cutout collision"
    );
    eprintln!("Negative control: original 2.5 mm J4 escape rejected by EdgeClearance.");
    for n in ["GHA", "GHB", "GHC", "GLA", "GLB", "GLC", "USB_DP", "USB_DM"] {
        let mm: f64 = board
            .traces
            .iter()
            .filter(|t| t.net == n)
            .map(|t| (t.start.x - t.end.x).hypot(t.start.y - t.end.y))
            .sum();
        eprintln!("{n}: {mm:.2} mm of trace (excludes via barrels)");
    }
    let label = "torc Si A1 / ENGINEERING STUDY / NO FAB";
    use vcad_ecad_pcb::dfm::{check_dfm, PcbFabProfile};
    if let Some(path) = std::env::var_os("TORC_DFM") {
        std::fs::write(
            path,
            serde_json::to_string_pretty(&check_dfm(&board, PcbFabProfile::Generic4Layer, None)?)?,
        )?;
    }
    doc.as_object_mut().unwrap().remove("pcb");
    doc["schematic"]["title"] = json!(label);
    for c in doc["schematic"]["components"].as_array_mut().unwrap() {
        let r = c["ref"].as_str().unwrap();
        let f = board.footprints.iter().find(|f| f.reference == r).unwrap();
        let labels:Vec<_>=match r {
            "U1"=>"VBAT PC13 PC14 PC15 PF0 PF1 NRST PA0 PA1 PA2 PA3 PA4 PA5 PA6 PA7 PC4 PB0 PB1 PB2 VREF+ VDDA PB10 VDD PB11 PB12 PB13 PB14 PB15 PC6 PA8 PA9 PA10 PA11 PA12 VDD PA13 PA14 PA15 PC10 PC11 PB3 PB4 PB5 PB6 PB7 PB8_BOOT0 PB9 VDD VSS_EP",
            "U2"=>"CPL CPH VM VDRAIN VCP GHA SHA GLA SPA SNA SNB SPB GLB SHB GHB GHC SHC GLC SPC SNC SOC SOB SOA VREF AGND nFAULT SDO SDI SCLK nSCS ENABLE INHA INLA INHB INLB INHC INLC DVDD GND VGLS EP",
            "U3"=>"SSD A Z MOSI CS B MISO GND PWM TEST MGL SCLK VDD NC SSCK MGH EP",
            "U4"=>"TXD GND VCC RXD VIO CANL CANH STB",
            "U5"=>"IN GND EN NC OUT",
            "U6"=>"VIN GND OUT",
            "D1"|"D2"|"D3"|"D4"=>"A K",
            "J4"|"J5"=>"VBUS48 GND CAN_H CAN_L",
            "J6"=>"GND USB5 CC1 SBU DP DM DP DM CC2 SBU USB5 GND",
            "J7"=>"VREF SWDIO SWCLK NRST GND",
            _ if r.starts_with('Q')=>"S S S G D",
            _=>"",
        }.split_whitespace().collect();
        let pins: Vec<_> = f
            .pads
            .iter()
            .map(|p| {
                let n = p.number.parse::<usize>().unwrap();
                let name = labels.get(n - 1).copied().unwrap_or(&p.number);
                let typ = match (r, n) {
                    // External sources in this bench harness: J4 injects the
                    // battery and return; J6 is the USB supply, not a host.
                    // Treat the bus-fed OR branch as the rail source for ERC;
                    // this is a power-source declaration, not reverse-leakage proof.
                    ("J4", 1 | 2) | ("J6", 2) | ("D3", 2) => "PowerOutput",
                    ("U1", 1 | 20 | 21 | 23 | 35 | 48 | 49)
                    | ("U2", 3 | 24 | 25 | 39 | 41)
                    | ("U3", 8 | 13 | 17)
                    | ("U4", 2 | 3 | 5)
                    | ("U5" | "U6", 1 | 2) => "PowerInput",
                    ("U2", 5 | 38 | 40) | ("U5", 5) | ("U6", 3) => "PowerOutput",
                    ("U2", 6 | 8 | 13 | 15 | 16 | 18 | 21..=23)
                    | ("U3", 1..=3 | 6 | 9 | 11 | 16)
                    | ("U4", 4) => "Output",
                    ("U3", 7) => "TriState",
                    ("U2", 26 | 27) => "OpenCollector",
                    ("U5", 4) | ("U3", 14) => "NotConnected",
                    ("U2", 4 | 7 | 9..=12 | 14 | 17 | 19 | 20 | 28..=37)
                    | ("U3", 4 | 5 | 10 | 12 | 15)
                    | ("U4", 1 | 8)
                    | ("U5", 3) => "Input",
                    ("U1", _) | ("U4", 6 | 7) => "Bidirectional",
                    _ => "Passive",
                };
                json!({"number":p.number,"name":name,"pin_type":typ,"position":{"x":0.0,"y":0.0}})
            })
            .collect();
        c["pins"] = json!(pins);
        c["position"] = json!({"x":0.0,"y":0.0});
    }
    doc["nodes"] = json!({"1":{"id":1,"name":label,"op":{"type":"PcbBoard","board":board}}});
    doc["materials"] = json!({"__pcb_fr4__":{"name":"__pcb_fr4__","color":[0.055,0.06,0.067],"roughness":0.6,"metallic":0}});
    doc["roots"] = json!([{"root":1,"material":"__pcb_fr4__"}]);
    doc["partIds"] = json!({"1":"0:1"});
    serde_json::to_writer(std::io::stdout(), &doc)?;
    Ok(())
}
