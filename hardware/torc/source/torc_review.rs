//! Run from the extracted review directory, using an A1 document on stdin.
use std::{fmt::Write, fs};
use vcad_ecad_pcb::{
    copper_pour::fill_zones,
    drc::{check_drc, net_islands},
};
use vcad_ir::{
    ecad::{Pcb, PcbLayer, Zone},
    Vec2,
};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut doc: serde_json::Value = serde_json::from_reader(std::io::stdin())?;
    let mut b: Pcb = serde_json::from_value(doc["nodes"]["1"]["op"]["board"].clone())?;
    let expected=[
        ("U1","V3 LED - - - - NRST IA IB BUS_MON TEMP ENC_CS SCK MISO MOSI - IC - - V3 V3 ENABLE V3 - nFAULT AL BL CL - AH BH CH USB_DM USB_DP V3 SWDIO SWCLK DRV_CS - - - - - - - CAN_RX CAN_TX V3 GND"),
        ("U2","CPL CPH VBUS48 VBUS48 VCP GHA U GLA SA GND GND SB GLB V GHB GHC W GLC SC GND IC IB IA V3 GND nFAULT MISO MOSI SCK DRV_CS ENABLE AH AL BH BL CH CL DVDD GND VGLS GND"),
        ("U3","- - - MOSI ENC_CS - MISO GND - GND - SCK V3 - - - GND"),
        ("U4","CAN_TX GND V3 CAN_RX V3 CAN_L CAN_H GND"),
        ("U5","OR5 GND OR5 - V3"),("U6","VBUS48 GND BUS5"),
        ("D2","USB5 OR5"),("D3","BUS5 OR5"),("D4","GND VBUS48"),
        ("J4","VBUS48 GND CAN_H CAN_L"),("J5","VBUS48 GND CAN_H CAN_L"),
        ("J6","GND USB5 CC1 - USB_DP USB_DM USB_DP USB_DM CC2 - USB5 GND"),
        ("R20","SA GND"),("R21","SB GND"),("R22","SC GND"),
        ("Q1","U U U GHA VBUS48"),("Q2","SA SA SA GLA U"),
        ("Q3","V V V GHB VBUS48"),("Q4","SB SB SB GLB V"),
        ("Q5","W W W GHC VBUS48"),("Q6","SC SC SC GLC W"),
        ("R2","MISO V3"),("R3","ENABLE GND"),("R4","DRV_CS V3"),("R5","ENC_CS V3"),
        ("R6","VBUS48 BUS_MID"),("R7","BUS_MID BUS_MON"),("R8","BUS_MON GND"),
        ("C2","CPL CPH"),("C3","VCP VBUS48"),("C4","VBUS48 GND"),
        ("C5","VGLS GND"),("C6","DVDD GND"),("C32","VBUS48 GND")
    ];
    let mut pinout = "ref,pad,signal,role,net,matrix_check\n".to_owned();
    let mut bom="ref,value,footprint,side,qty,population,pricing_candidate,unit_1_usd,tier_qty,unit_tier_usd,price_url\n".to_owned();
    let (mut q1, mut q100, mut priced, mut checked, mut count) = (0., 0., 0, 0, 0);
    let symbols = doc["schematic"]["components"].as_array().unwrap();
    for f in &b.footprints {
        let r = f.reference.as_str();
        if f.properties.contains_key("art") {
            continue;
        }
        let sym = symbols.iter().find(|s| s["ref"] == r).unwrap();
        let spec = expected.iter().find(|(k, _)| *k == r);
        if let Some((_, matrix)) = spec {
            assert_eq!(f.pads.len(), matrix.split_whitespace().count());
        }
        for p in &f.pads {
            count += 1;
            let pin = sym["pins"]
                .as_array()
                .unwrap()
                .iter()
                .find(|pin| pin["number"] == p.number)
                .unwrap();
            let n = p.net.as_deref().unwrap_or("-");
            if let Some((_, matrix)) = spec {
                assert_eq!(
                    Some(n),
                    matrix
                        .split_whitespace()
                        .nth(p.number.parse::<usize>()? - 1),
                    "{r}.{}",
                    p.number
                );
                checked += 1;
            }
            writeln!(
                pinout,
                "{r},{},{},{},{n},{}",
                p.number,
                pin["name"],
                pin["pin_type"],
                if spec.is_some() { "match" } else { "inventory" }
            )?;
        }
        if r == "U3" {
            assert!(!f.front && f.position == Vec2::new(30., 30.));
        }
        if matches!(r, "U1" | "U2" | "U3" | "U4" | "U5") || r.starts_with('Q') {
            let n = match r {
                "U1" => 48,
                "U2" => 40,
                "U3" => 16,
                _ => f.pads.len(),
            };
            let mut area = 0.;
            for i in 0..n {
                let a = f.pads[i].position;
                let c = f.pads[(i + 1) % n].position;
                area += a.x * c.y - a.y * c.x;
            }
            assert!(
                if f.front { area < 0. } else { area > 0. },
                "wrong package handedness: {r}"
            );
        }
        let offer = match r {
            "U1" => Some((
                "STM32G474CEU6",
                10.03,
                100,
                6.58890,
                "stmicroelectronics/STM32G474CEU6/10326774",
            )),
            "U2" => Some((
                "DRV8353SRTAR",
                5.28,
                100,
                3.37170,
                "texas-instruments/DRV8353SRTAR/10448389",
            )),
            "U3" => Some((
                "MA732GQ-Z",
                4.32,
                100,
                3.24770,
                "monolithic-power-systems-inc/MA732GQ-Z/15196210",
            )),
            "U4" => Some((
                "TCAN3413DDFR",
                1.46,
                100,
                0.85980,
                "texas-instruments/TCAN3413DDFR/22539636",
            )),
            "U5" => Some((
                "TPS7A2033PDBVR",
                0.35,
                100,
                0.18740,
                "texas-instruments/TPS7A2033PDBVR/13566866",
            )),
            "U6" => Some((
                "R-78HE5.0-0.3",
                6.54,
                100,
                5.86910,
                "recom-power/R-78HE5-0-0-3/10413762",
            )),
            _ if r.starts_with('Q') => Some((
                "BSC035N10NS5ATMA1",
                1.93,
                500,
                1.33692,
                "infineon-technologies/BSC035N10NS5ATMA1/5413653",
            )),
            _ => None,
        };
        let status = match r {
            "J1" | "J2" | "J3" | "J7" => "contact",
            "D4" | "R12" => "DNP",
            _ => "candidate",
        };
        let quote = if let Some((mpn, x, t, y, url)) = offer {
            priced += 1;
            q1 += x;
            q100 += y;
            format!("{mpn},{x:.5},{t},{y:.5},https://www.digikey.com/en/products/detail/{url}")
        } else {
            "UNPRICED,,,,".into()
        };
        writeln!(
            bom,
            "{r},\"{}\",{}, {},1,{status},{quote}",
            f.value,
            f.footprint_name,
            if f.front { "F" } else { "B" }
        )?;
    }
    fs::write("A2/pins.csv", pinout)?;
    fs::write("A2/bom.csv", bom)?;
    println!("Inventory {} symbols, {count} pads; matrix {checked} pads, {} designators. Package winding and encoder checks passed.",symbols.len(),expected.len());
    println!("Priced {priced} placements: USD {q1:.5} singles; USD {q100:.5} tier per board; 100-board lot USD {:.2}.",100.*q100);
    for v in [48., 54.6, 60., 72., 75.] {
        println!("Bus {v:.1}V: divider {:.3}V nominal, {:.3}V worst high (1%); capacitor energy {:.4}J at 94uF nominal.",v/25.,v*10.1/(237.6+10.1),0.5*94e-6*v*v);
    }
    for a in [20., 60.] {
        println!("{a}A constant two-switch example: FET pair {:.2}W at 3.5mOhm each; one 1mOhm shunt {:.2}W; shunt drop {:.0}mV.",a*a*0.007,a*a*0.001,a);
    }
    for q in [70., 87.] {
        println!("At {q} nC per FET and 20kHz: {:.2}mA total gate charge rate, {:.3} W delivered at 10V.",6.*q*0.02,6.*q*0.0002);
    }
    assert!(check_drc(&b).is_empty() && b.zones.is_empty());
    for (net, layer, x, y, w, h) in [
        ("GND", PcbLayer::In1Cu, 14.5, 8., 31., 44.),
        ("VBUS48", PcbLayer::In2Cu, 15., 6., 30., 16.),
    ] {
        let z: Zone = serde_json::from_value(
            serde_json::json!({"net":net,"layer":layer,"clearance":0.4,
            "outline":[Vec2::new(x,y),Vec2::new(x+w,y),Vec2::new(x+w,y+h),Vec2::new(x,y+h)],"minArea":0.8,"priority":1}),
        )?;
        let mut z = z;
        z.thermal_relief = vcad_ir::ecad::ThermalReliefStyle::Direct;
        b.zones.push(z);
    }
    for z in fill_zones(&b) {
        let mut area = 0.;
        for poly in &z.polygons {
            for (a, c) in poly.iter().zip(poly.iter().cycle().skip(1)) {
                area += (a.x * c.y - a.y * c.x) * 0.5;
            }
        }
        println!("Alternate fill {} {:?}: {} polygon rings including holes, signed area {:.2}mm2 inclusive of existing same-net copper",z.net,z.layer,z.polygons.len(),area);
    }
    let names = b.nets.iter().map(|n| n.name.clone()).collect::<Vec<_>>();
    let islands = net_islands(&b, &names);
    let issues = check_drc(&b);
    println!(
        "Alternate native DRC {}, split nets {}. No KiCad fill validation.",
        issues.len(),
        islands.values().filter(|&&i| i != 1).count()
    );
    for v in issues.iter().take(10) {
        println!("{:?}: {}", v.rule, v.message);
    }
    if issues.is_empty() && islands.values().all(|&i| i == 1) {
        doc["nodes"]["1"]["op"]["board"] = serde_json::to_value(b)?;
        doc["nodes"]["1"]["name"] = serde_json::json!("A1-P / native pours experiment / NO FAB");
        fs::write("A2/torc-a1-pours-study.vcad", serde_json::to_vec(&doc)?)?;
    }
    Ok(())
}
