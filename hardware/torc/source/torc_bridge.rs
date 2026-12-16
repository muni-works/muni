//! A2.0: bounded copper change on the checked A1 document. No footprint or net edits.
use serde_json::{json, Value};
use vcad_ecad_pcb::{
    dfm::{check_dfm, PcbFabProfile},
    drc::{check_drc, net_copper_islands, net_islands, single_layer_vias},
};
use vcad_ir::{
    ecad::{
        CopperSource, Pcb,
        PcbLayer::{self, *},
        Trace, Via, ViaType,
    },
    Vec2,
};

fn path(b: &mut Pcb, layer: PcbLayer, width: f64, points: &[(f64, f64)]) {
    for s in points.windows(2) {
        b.traces.push(Trace {
            layer,
            net: "GND".into(),
            width,
            source: Some(CopperSource::Manual),
            start: Vec2::new(s[0].0, s[0].1),
            end: Vec2::new(s[1].0, s[1].1),
        });
    }
}

// Test both pads. The old trunk test included the bulk caps but omitted these MLCCs.
fn links(b: &Pcb, width: f64) -> [bool; 3] {
    let mut t = b.clone();
    t.traces.retain(|s| s.width >= width);
    let joined = |net: &str, a: String, z: String| {
        net_copper_islands(&t, net).iter().any(|island| {
            let has = |id: &str| {
                island
                    .pads
                    .iter()
                    .any(|p| format!("{}.{}", p.reference, p.number) == id)
            };
            has(&a) && has(&z)
        })
    };
    [0, 1, 2].map(|i| {
        joined(
            "VBUS48",
            format!("C{}.1", 20 + i),
            format!("Q{}.5", 1 + 2 * i),
        ) && joined("GND", format!("C{}.2", 20 + i), format!("R{}.2", 20 + i))
    })
}

// Straight-line pad-center proxy only. Keep the driver orientation fixed;
// Qx.3 is the source next to its gate. This is neither routing nor extraction.
fn survey(b: &Pcb) {
    let pad = |reference: &str, number: u8| {
        let f = b
            .footprints
            .iter()
            .find(|f| f.reference == reference)
            .unwrap();
        assert_eq!(f.rotation, 0.);
        let p = f
            .pads
            .iter()
            .find(|p| p.number == number.to_string())
            .unwrap();
        Vec2::new(f.position.x + p.position.x, f.position.y + p.position.y)
    };
    let distance = |a: Vec2, b: Vec2| (a.x - b.x).hypot(a.y - b.y);
    for name in ["C4", "C32"] {
        eprintln!(
            "VM to {name}.1: {:.2} mm XY",
            distance(pad("U2", 3), pad(name, 1))
        );
    }
    let origin = b
        .footprints
        .iter()
        .find(|f| f.reference == "U2")
        .unwrap()
        .position;
    for (x, y) in [
        (origin.x, origin.y),
        (24.25, 28.5),
        (36.75, 29.5),
        (30., 28.5),
    ] {
        let driver = |n| {
            let p = pad("U2", n);
            Vec2::new(p.x + x - origin.x, p.y + y - origin.y)
        };
        let mut spans = Vec::new();
        for (i, (out, ret)) in [(6, 7), (8, 9), (15, 14), (13, 12), (16, 17), (18, 19)]
            .into_iter()
            .enumerate()
        {
            let q = format!("Q{}", i + 1);
            spans.push(distance(driver(out), pad(&q, 4)) + distance(driver(ret), pad(&q, 3)));
        }
        eprintln!(
            "U2 ({x},{y}) pad spans {spans:.2?}, sum {:.2} mm",
            spans.iter().sum::<f64>()
        );
    }
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut doc: Value = serde_json::from_reader(std::io::stdin())?;
    let mut b: Pcb = serde_json::from_value(doc["nodes"]["1"]["op"]["board"].clone())?;
    assert_eq!((b.traces.len(), b.vias.len(), b.nets.len()), (685, 144, 55));
    assert!(b.zones.is_empty() && b.trace_arcs.is_empty());
    assert_eq!(links(&b, 0.), [true; 3]);
    assert_eq!(links(&b, 0.70), [false; 3]);
    let via_start = b.vias.len();
    let mut removed = 0.;
    b.traces.retain(|t| {
        let drop = t.net == "GND"
            && t.layer == FCu
            && t.width == 0.15
            && t.start.y < 22.
            && t.start.x > 23.
            && t.end.y <= 22.8;
        if drop {
            removed += (t.start.x - t.end.x).hypot(t.start.y - t.end.y);
        }
        !drop
    });
    assert_eq!(b.traces.len(), 673);
    eprintln!("A1: removed {removed:.2} mm total shared network (12 segments, 0.15 mm).");
    // Each branch reaches its own shunt bank on In1. Avoid the plated phase lugs.
    let routes: [&[(f64, f64)]; 3] = [
        &[(43.85, 12.55), (43.85, 13.6), (40.35, 17.1), (40.35, 24.35)],
        &[
            (33.85, 12.55),
            (33.0, 13.4),
            (33.0, 18.8),
            (30.2, 21.6),
            (30.2, 24.35),
        ],
        &[
            (24.22, 12.45),
            (22.7, 13.97),
            (22.7, 15.3),
            (19.6, 18.4),
            (19.6, 23.75),
        ],
    ];
    for (i, pts) in routes.iter().enumerate() {
        let x = 43.85 - 10. * i as f64;
        let (cx, cy) = pts[0];
        path(&mut b, FCu, 1.0, &[(x, 11.42), (cx, cy)]);
        path(&mut b, FCu, 0.75, &[(cx - 0.5, cy), (cx + 0.5, cy)]);
        for dx in [-0.5, 0.5] {
            b.vias.push(Via {
                net: "GND".into(),
                position: Vec2::new(cx + dx, cy),
                diameter: 0.70,
                drill: 0.35,
                start_layer: FCu,
                end_layer: BCu,
                via_type: Some(ViaType::Through),
                source: Some(CopperSource::Manual),
            });
        }
        path(&mut b, In1Cu, 1.6, pts);
    }
    let names: Vec<_> = b.nets.iter().map(|n| n.name.clone()).collect();
    let drc = check_drc(&b);
    for issue in &drc {
        eprintln!("{issue:?}");
    }
    let islands = net_islands(&b, &names);
    let open: Vec<_> = names.iter().filter(|n| islands[*n] != 1).collect();
    eprintln!(
        "A2: {} traces, {} vias, {} DRC, split nets {open:?}",
        b.traces.len(),
        b.vias.len(),
        drc.len()
    );
    assert!(drc.is_empty() && open.is_empty() && single_layer_vias(&b).is_empty());
    assert_eq!(links(&b, 0.70), [true; 3]);
    survey(&b);
    for i in 0..3 {
        let mut fault = b.clone();
        fault.vias.drain(via_start + 2 * i..via_start + 2 * i + 2);
        let mut want = [true; 3];
        want[i] = false;
        assert_eq!(
            links(&fault, 0.),
            want,
            "unexpected alternate return at C{}",
            20 + i
        );
    }
    eprintln!("Wide cap links: A1 0/3, A2 3/3. All three return-pair removal controls passed.");
    let dfm = check_dfm(&b, PcbFabProfile::Generic4Layer, None)?;
    let report = serde_json::to_value(&dfm)?;
    eprintln!(
        "Generic 4L errors {}, warning classes {}",
        report["error_count"], report["warning_count"]
    );
    assert_eq!(report["error_count"], 0);
    assert_eq!(report["warning_count"], 1);
    let warnings: Vec<_> = report["rules"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|r| r["passed"] == false)
        .collect();
    assert_eq!(warnings[0]["rule"], "via_in_pad");
    assert_eq!(warnings[0]["violations"], 12);
    if let Some(file) = std::env::var_os("TORC_DFM") {
        std::fs::write(file, serde_json::to_string_pretty(&dfm)?)?;
    }
    let title = json!("torc Si A2.0 / BRIDGE RETURN STUDY / NO FAB");
    doc["nodes"]["1"]["op"]["board"] = json!(b);
    doc["nodes"]["1"]["name"] = title.clone();
    doc["schematic"]["title"] = title;
    serde_json::to_writer(std::io::stdout(), &doc)?;
    Ok(())
}
