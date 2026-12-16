use vcad_ecad_symbols::{parse_kicad_pcb, write_kicad_project};
use vcad_ir::ecad::Pcb;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut doc: serde_json::Value = serde_json::from_reader(std::io::stdin())?;
    let mut board: Pcb = serde_json::from_value(doc["nodes"]["1"]["op"]["board"].take())?;
    let issues = vcad_ecad_symbols::kicad_write::kicad_via_diameter_issues(&board);
    if !issues.is_empty() {
        return Err(format!("{} vias below exported KiCad diameter limits", issues.len()).into());
    }
    let target = std::path::PathBuf::from(std::env::args().nth(1).unwrap());
    let sheet: vcad_ir::ecad::SchematicSheet = serde_json::from_value(doc["schematic"].take())?;
    // KiCad names each explicitly unconnected pad in a linked project.
    for f in &mut board.footprints {
        if f.properties.contains_key("art") {
            assert!(f.pads.is_empty());
            continue;
        }
        let c = sheet
            .components
            .iter()
            .find(|c| c.reference == f.reference)
            .unwrap();
        for p in &mut f.pads {
            if p.net.is_some() {
                continue;
            }
            let pin = c.pins.iter().find(|pin| pin.number == p.number).unwrap();
            let name = format!("unconnected-({}-{}-Pad{})", f.reference, pin.name, p.number);
            board.nets.push(vcad_ir::ecad::Net {
                id: name.clone(),
                name: name.clone(),
            });
            p.net = Some(name);
        }
    }
    let files = write_kicad_project(
        &sheet,
        &board,
        target.file_stem().unwrap().to_str().unwrap(),
    );
    let text = &files
        .iter()
        .find(|(path, _)| path.ends_with(".kicad_pcb"))
        .unwrap()
        .1;
    let loaded = parse_kicad_pcb(&text)?;
    let counts = |b: &Pcb| {
        (
            b.footprints.len(),
            b.traces.len(),
            b.vias.len(),
            b.nets.len(),
            b.outline.cutouts.len(),
            b.stackup.layers.len(),
        )
    };
    eprintln!(
        "(footprints, traces, vias, nets, cutouts, layers): {:?} -> {:?}",
        counts(&board),
        counts(&loaded)
    );
    let (f, t, v, n, _, l) = counts(&loaded);
    assert_eq!(
        (f, t, v, n, l),
        (
            board.footprints.len(),
            board.traces.len(),
            board.vias.len(),
            board.nets.len(),
            4
        )
    );
    assert_eq!(board.outline.cutouts.len(), 4);
    // The vcad reader only retains the exterior; check every exported ring directly.
    let mut edges = text.split("(gr_line\n").skip(1);
    for ring in std::iter::once(&board.outline.vertices).chain(&board.outline.cutouts) {
        for (a, b) in ring.iter().zip(ring.iter().cycle().skip(1)) {
            let edge = edges.next().unwrap();
            assert!(edge.contains("(layer \"Edge.Cuts\")"));
            let mut coords = edge
                .lines()
                .take(2)
                .flat_map(|line| line.trim().trim_end_matches(')').split_whitespace().skip(1));
            for p in [a.x, a.y, b.x, b.y] {
                assert!((coords.next().unwrap().parse::<f64>()? - p).abs() < 0.00001);
            }
        }
    }
    assert!(edges.next().is_none());
    let sch = &files[1].1;
    let lib = sch
        .split_once("\n\t(lib_symbols\n")
        .unwrap()
        .1
        .split_once("\n\t)\n")
        .unwrap()
        .0;
    let lib = lib.replace("(symbol \"vcad:", "(symbol \"");
    std::fs::write(
        target.with_file_name("vcad.kicad_sym"),
        format!("(kicad_symbol_lib (version 20241209) (generator vcad)\n{lib}\n)\n"),
    )?;
    std::fs::write(
        target.with_file_name("sym-lib-table"),
        r#"(sym_lib_table (version 7)
 (lib (name "vcad")(type "KiCad")(uri "${KIPRJMOD}/vcad.kicad_sym")(options "")(descr "Generated torc connectivity symbols"))) "#,
    )?;
    for (name, contents) in files {
        std::fs::write(target.with_file_name(name), contents)?;
    }
    Ok(())
}
