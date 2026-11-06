// per trace segment: path, started_unix_s, n lowstate, temp p50 (max parallel motor temp), gyro |w| rms, |acc| sd, odom path m
mod trace;
use trace::{Record, TraceReader};
fn main() {
    for p in std::env::args().skip(1) {
        let Ok(f) = std::fs::File::open(&p) else { continue };
        let Ok(mut r) = TraceReader::new(std::io::BufReader::new(f)) else { println!("{p}\tTORN"); continue };
        let start = r.header.get("started_unix_ns").and_then(|v| v.as_str().and_then(|s| s.parse::<f64>().ok()).or(v.as_f64())).unwrap_or(f64::NAN) * 1e-9;
        let (mut n, mut temps, mut g2, mut a1, mut a2) = (0usize, Vec::new(), 0f64, 0f64, 0f64);
        let (mut last, mut path): (Option<(f64, f64)>, f64) = (None, 0.0);
        while let Ok(Some(rec)) = r.next_record() {
            match rec {
                Record::LowState { state, .. } => {
                    n += 1;
                    let np = (state.n_parallel as usize).min(state.parallel.len());
                    let mx = state.parallel[..np].iter().map(|m| m.temperature as f64).fold(f64::NAN, f64::max);
                    if mx.is_finite() && mx > 1.0 && n % 50 == 0 { temps.push(mx); }
                    g2 += state.gyro.iter().map(|v| (*v as f64).powi(2)).sum::<f64>();
                    let a = state.acc.iter().map(|v| (*v as f64).powi(2)).sum::<f64>().sqrt();
                    a1 += a; a2 += a * a;
                }
                Record::Odometer { odom, .. } => {
                    let q = (odom.x as f64, odom.y as f64);
                    if let Some(l) = last { let d = ((q.0 - l.0).powi(2) + (q.1 - l.1).powi(2)).sqrt(); if d < 0.5 { path += d; } }
                    last = Some(q);
                }
                _ => {}
            }
        }
        temps.sort_by(|a, b| a.total_cmp(b));
        let med = if temps.is_empty() { f64::NAN } else { temps[temps.len() / 2] };
        let nf = n.max(1) as f64;
        let asd = (a2 / nf - (a1 / nf).powi(2)).max(0.0).sqrt();
        println!("{p}\t{start:.0}\t{n}\t{med:.1}\t{:.4}\t{asd:.4}\t{path:.3}", (g2 / nf).sqrt());
    }
}
