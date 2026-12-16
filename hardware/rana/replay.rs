//! Operating-point replay of solved finite-ring harmonics. Not a field solver.
use std::{
    f64::consts::TAU,
    io::{self, Read},
};

struct Case {
    r: f64,
    l: f64,
    modes: Vec<[f64; 4]>,
}

struct Point {
    torque: f64, // micro-newton metres
    net: f64,
    input: f64,
    current: f64,
}

impl Case {
    fn point(&self, bus: f64, loss: f64, hz: f64, rpm: f64) -> Point {
        let w = TAU * hz;
        let speed = rpm * TAU / 60.;
        let (mut re, mut im) = (2. * self.r, w * self.l);
        let (mut torque, mut cage) = (0., 0.);
        for &[n, m, r, l] in &self.modes {
            let slip = w - n * speed;
            let z2 = r * r + (slip * l).powi(2);
            // Mesh current per primary ampere: -j slip M / (R + j slip L).
            let a = -slip * slip * m * l / z2;
            let b = -slip * m * r / z2;
            re -= w * 8. * m * b;
            im += w * 8. * m * a;
            torque += 24. * n * r * slip * m * m / z2;
            cage += 24. * r * (a * a + b * b);
        }
        let cap = 0.9 * bus / 6_f64.sqrt();
        let current = (loss / (6. * self.r)).sqrt().min(cap / re.hypot(im));
        let i2 = current * current;
        let input = 3. * re * i2;
        assert!((input - (6. * self.r + cage + torque * speed) * i2).abs() < 1e-9);
        assert!(6. * self.r * i2 <= loss + 1e-9 && re.hypot(im) * current <= cap + 1e-9);
        let torque = torque * i2 * 1e6;
        let air =
            1e6 * TAU / 2. * 1.85e-5 * speed * (0.029_f64.powi(4) - 0.007_f64.powi(4)) / 0.001;
        Point {
            torque,
            net: torque - air - 5.,
            input,
            current,
        }
    }
}

fn main() {
    let mut data = String::new();
    io::stdin().read_to_string(&mut data).unwrap();
    let mut count = 0;
    for row in data.lines() {
        let fields: Vec<f64> = row.split_whitespace().map(|x| x.parse().unwrap()).collect();
        let &[r, mur, mm, l, ref terms @ ..] = fields.as_slice() else {
            panic!("missing parameters")
        };
        assert!(!terms.is_empty() && terms.len() % 4 == 0);
        let c = Case {
            r,
            l,
            modes: terms
                .chunks_exact(4)
                .map(|m| m.try_into().unwrap())
                .collect(),
        };
        for bus in [12., 24., 36., 48., 60.] {
            for loss in [1., 2.5, 5., 10.] {
                for hz in [500., 1000., 2000., 4000., 8000.] {
                    for rpm in (0..=5000).step_by(100) {
                        c.point(bus, loss, hz, rpm as f64);
                        count += 1;
                    }
                }
            }
        }
        let at = |rpm| c.point(48., 5., 4000., rpm);
        let p = at(1000.);
        let start = at(0.).torque;
        println!("mu_r={mur} t={mm}mm: start {start:.2} uNm; 1000 rpm {:.2} uNm, {:.3} Arms, {:.3} W ideal input, {:.2} mW net",p.torque,p.current,p.input,p.net*TAU/60.);
        if mur == 2200. && mm == 1.5 {
            assert!((start - 73.38).abs() < 0.01 && (p.torque - 72.67).abs() < 0.01);
            let seconds: f64 = (0..1000)
                .map(|i| {
                    let net = at(i as f64 + 0.5).net;
                    assert!(net > 0.);
                    5. * TAU / 60. / net
                })
                .sum();
            assert!((seconds - 7.95).abs() < 0.01);
            println!("0 to 1000 rpm: {seconds:.2} s, ideal 5e-6 kg m^2 inertia");
        }
    }
    assert_eq!(count, 25500);
    println!("{count} power balance, voltage and copper loss checks passed");
}
