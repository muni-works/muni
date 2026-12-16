//! Materialize the A1 starting point from the verified A02 snapshot.
use std::{fs, path::Path};
use vcad_ir::ecad::{Pcb, PcbLayer};
fn main() {
    let dir = std::env::args().nth(1).unwrap();
    let dir = Path::new(&dir);
    let lib = dir.join("A1/Muni.pretty");
    for entry in fs::read_dir(dir.join("A02/Muni.pretty")).unwrap() {
        let path = entry.unwrap().path();
        if !path.to_str().unwrap().ends_with(".kicad_mod") {
            continue;
        }
        let mut out = String::new();
        for (i, line) in fs::read_to_string(&path).unwrap().lines().enumerate() {
            if line.contains("(fp_line") {
                // Logo is now independent artwork. Replace A0 glyph with 1.
                if i < 93 {
                    continue;
                }
                if (115..120).contains(&i) && i != 117 {
                    continue;
                }
                let (start, rest) = line.split_once("(start ").unwrap();
                let (a, rest) = rest.split_once(") (end ").unwrap();
                let (b, rest) = rest.split_once(')').unwrap();
                let flip = |p: &str| {
                    let (x, y) = p.split_once(' ').unwrap();
                    format!(
                        "{} {}",
                        x,
                        -y.parse::<f64>().unwrap() - if i < 120 { 3.25 } else { 0. }
                    )
                };
                out += &format!("{start}(start {}) (end {}){rest}\n", flip(a), flip(b));
                continue;
            }
            if let Some((a, b)) = line.split_once("(at ") {
                let (p, c) = b.split_once(')').unwrap();
                let (x, y) = p.split_once(' ').unwrap();
                let y = -y.parse::<f64>().unwrap();
                out += &format!("{a}(at {x} {y}){c}\n");
            } else {
                out += &format!("{line}\n");
            }
        }
        fs::write(
            lib.join(
                path.file_name()
                    .unwrap()
                    .to_str()
                    .unwrap()
                    .replace("A0_", "A1_"),
            ),
            out.replace("A0_", "A1_"),
        )
        .unwrap();
    }
    let doc: serde_json::Value =
        serde_json::from_reader(fs::File::open(dir.join("A02/torc-a02.vcad")).unwrap()).unwrap();
    let b: Pcb = serde_json::from_value(doc["nodes"]["1"]["op"]["board"].clone()).unwrap();
    let mut out = String::new();
    for line in fs::read_to_string(dir.join("A02/torc.loon"))
        .unwrap()
        .lines()
    {
        if line.contains("Locked routing") {
            break;
        }
        let line = line
            .replace("A0_", "A1_")
            .replace("A0.1", "A1")
            .replace("A0.2", "A1")
            .replace(
                "Legacy Y-up trial patterns. See A1 for KiCad top-view handedness correction.",
                "KiCad top view, Y down. Component patterns remain provisional.",
            )
            .replace("3V3 LDO TBD", "TPS7A2033PDBVR")
            .replace("\"100k\"", "\"120k\"");
        if line.contains("[EcadPlace") {
            let mut p = line.split_whitespace().collect::<Vec<_>>();
            assert_eq!(p[4], "0]");
            if p[1] == "\"D1\"" {
                p[2] = "41.43";
            }
            if p[1] == "\"R11\"" {
                p[2] = "38.79";
            }
            let y = format!(
                "{:.5}",
                60. - p[3].parse::<f64>().unwrap() - if p[1] == "\"R11\"" { 0.12 } else { 0. }
            );
            p[3] = &y;
            out += &format!("  {}\n", p.join(" "));
        } else if line.contains("\"USB5\"") && !line.contains("\"J6.") {
            out += &format!("{}\n", line.replace("USB5", "OR5"));
        } else {
            out += &format!("{line}\n");
        }
    }
    out += include_str!("torc_power.loon");
    out+="\n  ; Retain A02 copper in the corrected coordinate system, except USB supply and GHB detour.\n";
    for mut t in b.traces {
        if t.net == "GND" && t.start.x == 40.9 && t.start.y == 23.0 && t.end.x == 41.0 {
            continue;
        }
        if t.net == "GHA" && t.layer == PcbLayer::FCu {
            if t.start.x == 26.07 {
                continue;
            }
            if t.end.x == 26.07 {
                t.end.x = 25.999289;
            }
        }
        if t.net == "CAN_L" && t.start.x == 43.7 && t.end.x == 43.6 {
            continue;
        }
        if t.net == "CAN_L" && t.start.x == 43.7 && t.end.x == 43.7 {
            t.end.y = 22.1;
        }
        if t.net == "LED_A" {
            continue;
        }
        if t.net == "GND" && t.start.x == 17.35 && t.end.x == 25.5 && t.layer == PcbLayer::In1Cu {
            out+="  [EcadTrace 17.35 23.75 22.25 23.75 2.45 \"In1Cu\" \"GND\"]\n  [EcadTrace 22.25 23.75 25.5 23.75 2.45 \"In1Cu\" \"GND\"]\n";
            continue;
        }
        if t.net == "USB5" || (t.net == "GHB" && t.layer == PcbLayer::BCu) {
            continue;
        }
        out += &format!(
            "  [EcadTrace {:.8} {:.8} {:.8} {:.8} {} \"{:?}\" \"{}\"]\n",
            t.start.x,
            60. - t.start.y,
            t.end.x,
            60. - t.end.y,
            t.width,
            t.layer,
            t.net
        );
    }
    for v in b.vias {
        if v.net == "USB5" {
            continue;
        }
        out += &format!(
            "  [EcadVia {:.8} {:.8} {} {} \"{}\"]\n",
            v.position.x,
            60. - v.position.y,
            v.diameter,
            v.drill,
            v.net
        );
    }
    fs::write(dir.join("A1/torc.loon"), out + "]\n").unwrap();
}
