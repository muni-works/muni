use vcad_ecad_pcb::{router::maze, CopperGeom, RouteSession, SpatialIndex};
use vcad_ir::{
    ecad::{Pcb, PcbLayer::*},
    Vec2,
};
fn main() {
    let doc: serde_json::Value = serde_json::from_reader(std::io::stdin()).unwrap();
    let b: Pcb = serde_json::from_value(doc["nodes"]["1"]["op"]["board"].clone()).unwrap();
    let index = SpatialIndex::from_pcb(&b);
    let mut sites = vec![];
    for i in 110..480 {
        for j in 85..265 {
            let x = i as f64 / 10.;
            let y = j as f64 / 10.;
            if (30. - x).abs() < 7. && y > 19. {
                continue;
            }
            if ((x - 30.).abs() + 6.25).hypot((y - 30.).abs() + 4.9) > 29.5 {
                continue;
            }
            if [11.97_f64, 48.03]
                .iter()
                .any(|u| (x - u).abs() < 7.6 && (y - 11.97).abs() < 6.3)
            {
                continue;
            }
            if [20., 40.].iter().any(|u| (x - u).abs() < 10.6 && y < 19.) {
                continue;
            }
            for sign in [1., -1.] {
                let ok = ["VBUS48", "GND", "BUS5"]
                    .iter()
                    .enumerate()
                    .all(|(k, net)| {
                        let q = Vec2::new(x + (k as f64 - 1.) * 2.54 * sign, y);
                        let g = CopperGeom::Disc {
                            center: q,
                            r: 0.925,
                        };
                        index
                            .query_region([q.x - 1.15, q.y - 1.15], [q.x + 1.15, q.y + 1.15])
                            .iter()
                            .all(|c| c.net == *net || g.distance_to(&c.geom) > 0.17)
                            && b.vias
                                .iter()
                                .all(|v| (v.position.x - q.x).hypot(v.position.y - q.y) > 1.34)
                    });
                if ok {
                    sites.push(((x - 23.).hypot(y - 13.), x, y, sign));
                }
            }
        }
    }
    sites.sort_by(|a, b| a.0.total_cmp(&b.0));
    eprintln!(
        "Module pin-row candidates {:?}",
        &sites[..sites.len().min(6)]
    );
    let s = RouteSession::from_pcb(&b);
    for net in ["GHB", "GHA", "GHC", "GLA", "GLB", "GLC"] {
        let pts: Vec<_> = b
            .vias
            .iter()
            .filter(|v| v.net == net)
            .map(|v| v.position)
            .collect();
        for l in [FCu, In1Cu, In2Cu, BCu] {
            let r = maze::route_net_maze(
                &s,
                &b.outline.vertices,
                l,
                net,
                pts[0],
                *pts.last().unwrap(),
                0.15,
            );
            if r.success {
                let len: f64 = r
                    .segments
                    .iter()
                    .map(|(a, b)| (a.x - b.x).hypot(a.y - b.y))
                    .sum();
                eprintln!("{net} {l:?} {len:.2}mm");
                if net == "GHB" {
                    eprintln!("{:?}", r.segments);
                }
            }
        }
    }
}
