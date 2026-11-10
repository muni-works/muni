//! Self-gap toy: does the E0 stability gap grow with behavior variety?
//!
//! Pre-stated in muni `paper/ipse/data/selfgap/PREREG.md`, committed before any
//! scored run. Trains the real `Mtrssm` on a synthetic world in which
//! interoceptive dynamics are shared across behaviors, then scores it with E0's
//! statistics (§3, amendments 2 and 3).
//!
//!     selfgap pilot               # losses and head R^2 only, seeds 9000+
//!     selfgap run out.csv         # the pre-stated grid and controls
//!     selfgap summary out.csv     # slopes, intervals, verdict

use ipse_world::{BoundaryMode, Clock, Mlp, Mtrssm, MtrssmConfig, RssmConfig};
use rayon::prelude::*;
use std::fmt::Write as _;
use std::sync::atomic::{AtomicUsize, Ordering};
use tang_tensor::{Shape, Tensor};
use tang_train::{Module, ModuleAdam, Optimizer, Rng};

const T: usize = 48;
const K: usize = 16;
const NI: usize = 3;
const NE: usize = 14;
const OBS: usize = NI + NE;
const ACT: usize = 2;
const WINDOWS: usize = T / K;
const MAX_B: usize = 7;
const RUNS_PER_B: usize = 30;
const PERMS: usize = 10_000;

fn t(v: Vec<f64>) -> Tensor<f64> {
    let n = v.len();
    Tensor::new(v, Shape::from_slice(&[n]))
}

#[derive(Clone, Copy, PartialEq)]
enum Cond {
    Main,
    NoShare,
    Unlimited,
}

impl Cond {
    fn name(self) -> &'static str {
        match self {
            Cond::Main => "main",
            Cond::NoShare => "noshare",
            Cond::Unlimited => "unlimited",
        }
    }
}

struct World {
    load: [[f64; ACT]; MAX_B],
    a: [[[f64; ACT]; NI]; MAX_B],
    c: [[f64; NI]; MAX_B],
    w: [[[f64; NE]; 2]; MAX_B],
    m: [[f64; 2]; MAX_B],
    shared: bool,
}

impl World {
    /// Everything per behavior is drawn up front, so a world with B behaviors is
    /// a prefix of the world with B + 1.
    fn new(seed: u64, shared: bool) -> Self {
        let mut r = Rng::new(seed.wrapping_mul(7919).wrapping_add(11));
        let mut w = World {
            load: [[0.0; ACT]; MAX_B],
            a: [[[0.0; ACT]; NI]; MAX_B],
            c: [[0.0; NI]; MAX_B],
            w: [[[0.0; NE]; 2]; MAX_B],
            m: [[0.0; 2]; MAX_B],
            shared,
        };
        for b in 0..MAX_B {
            for x in w.load[b].iter_mut() {
                *x = r.normal();
            }
            for row in w.a[b].iter_mut() {
                for x in row.iter_mut() {
                    *x = 0.7 * r.normal();
                }
            }
            for x in w.c[b].iter_mut() {
                *x = 0.5 * r.normal();
            }
            for x in w.m[b].iter_mut() {
                *x = r.normal();
            }
            // A random orthonormal 14x2 frame, by Gram-Schmidt.
            let mut u = [0.0; NE];
            let mut v = [0.0; NE];
            for i in 0..NE {
                u[i] = r.normal();
                v[i] = r.normal();
            }
            let nu = u.iter().map(|x| x * x).sum::<f64>().sqrt();
            u.iter_mut().for_each(|x| *x /= nu);
            let d: f64 = u.iter().zip(&v).map(|(a, b)| a * b).sum();
            for i in 0..NE {
                v[i] -= d * u[i];
            }
            let nv = v.iter().map(|x| x * x).sum::<f64>().sqrt();
            v.iter_mut().for_each(|x| *x /= nv);
            w.w[b] = [u, v];
        }
        w
    }
}

struct Episode {
    obs: Vec<Tensor<f64>>,
    act: Vec<Tensor<f64>>,
    act_win: Vec<[f64; ACT]>,
    int_win: Vec<[f64; NI]>,
    ext_win: Vec<[f64; NE]>,
}

fn episode(w: &World, b: usize, r: &mut Rng) -> Episode {
    let body = if w.shared { 0 } else { b };
    let theta = [r.normal(), r.normal()];
    let u = [r.normal(), r.normal()];
    let phase = r.next_f64() * std::f64::consts::TAU;
    let mut y = w.load[b];
    let (mut obs, mut act) = (Vec::with_capacity(T), Vec::with_capacity(T));
    let mut act_win = vec![[0.0; ACT]; WINDOWS];
    let mut int_win = vec![[0.0; NI]; WINDOWS];
    let mut ext_win = vec![[0.0; NE]; WINDOWS];
    for step in 0..T {
        let s = step as f64;
        let a = [
            w.load[b][0] + 0.3 * (0.11 * s + phase).sin(),
            w.load[b][1] + 0.3 * (0.07 * s + phase).cos(),
        ];
        for j in 0..ACT {
            y[j] = 0.8 * y[j] + 0.2 * a[j];
        }
        let mut o = Vec::with_capacity(OBS);
        for i in 0..NI {
            let ay = w.a[body][i][0] * y[0] + w.a[body][i][1] * y[1];
            o.push(ay * (1.0 + 0.5 * theta[0]) + w.c[body][i] * theta[1] + 0.05 * r.normal());
        }
        for i in 0..NE {
            o.push(
                w.w[b][0][i] * (w.m[b][0] + u[0])
                    + w.w[b][1][i] * (w.m[b][1] + u[1])
                    + 0.05 * r.normal(),
            );
        }
        let win = step / K;
        for j in 0..ACT {
            act_win[win][j] += a[j] / K as f64;
        }
        for i in 0..NI {
            int_win[win][i] += o[i] / K as f64;
        }
        for i in 0..NE {
            ext_win[win][i] += o[NI + i] / K as f64;
        }
        obs.push(t(o));
        act.push(t(a.to_vec()));
    }
    Episode {
        obs,
        act,
        act_win,
        int_win,
        ext_win,
    }
}

struct Agent {
    enc: Mlp<f64>,
    m: Mtrssm<f64>,
    dec: Mlp<f64>,
    head_i: Mlp<f64>,
    head_e: Mlp<f64>,
    sd: usize,
    hd: usize,
    ld: usize,
}

fn head_in(s: &[f64], a: &[f64; ACT]) -> Tensor<f64> {
    let mut v = s.to_vec();
    v.extend_from_slice(a);
    t(v)
}

impl Agent {
    fn new(cond: Cond, seed: u64) -> Self {
        let (sd, beta_slow, fb_slow) = match cond {
            Cond::Unlimited => (32, 0.0, 0.0),
            _ => (8, 0.01, 0.02),
        };
        let cfg = MtrssmConfig {
            fast: RssmConfig {
                latent_dim: 6,
                hidden_dim: 24,
                action_dim: ACT,
                slow_dim: sd,
                embed_dim: 16,
                head_hidden: 24,
                beta: 0.001,
                free_bits: 0.01,
            },
            slow_hidden_dim: 24,
            slow_head_hidden: 24,
            window: K,
            beta_slow,
            free_bits_slow: fb_slow,
            boundary: BoundaryMode::Carry,
            clock: Clock::Fixed,
        };
        let (hd, ld) = (cfg.fast.hidden_dim, cfg.fast.latent_dim);
        Agent {
            enc: Mlp::new(&[OBS, 32, cfg.fast.embed_dim], seed + 1),
            m: Mtrssm::new(cfg, seed + 2),
            dec: Mlp::new(&[hd + ld + sd, 32, OBS], seed + 3),
            head_i: Mlp::new(&[sd + ACT, 32, NI], seed + 4),
            head_e: Mlp::new(&[sd + ACT, 32, NE], seed + 5),
            sd,
            hd,
            ld,
        }
    }

    fn train_step(&mut self, ep: &Episode, opt: &mut ModuleAdam, r: &mut Rng) {
        for p in self
            .enc
            .parameters_mut()
            .into_iter()
            .chain(self.dec.parameters_mut())
            .chain(self.head_i.parameters_mut())
            .chain(self.head_e.parameters_mut())
        {
            p.zero_grad();
        }
        self.m.zero_grad();
        self.enc.reset();
        self.m.reset();
        self.dec.reset();
        self.head_i.reset();
        self.head_e.reset();

        let (hd, ld, sd) = (self.hd, self.ld, self.sd);
        let mut recons = Vec::with_capacity(T);
        let mut preds: Vec<Option<(Tensor<f64>, Tensor<f64>)>> = Vec::with_capacity(T);
        for step in 0..T {
            let e = self.enc.forward_step(&ep.obs[step]);
            let out = self.m.step(&ep.act[step], &e, r);
            let mut d = out.h.data().to_vec();
            d.extend_from_slice(out.z.data());
            d.extend_from_slice(out.s.data());
            recons.push(self.dec.forward_step(&t(d)));
            preds.push((step >= K).then(|| {
                let x = head_in(out.s.data(), &ep.act_win[step / K]);
                (
                    self.head_i.forward_step(&x),
                    self.head_e.forward_step(&x),
                )
            }));
        }
        for step in (0..T).rev() {
            let g = t(recons[step]
                .data()
                .iter()
                .zip(ep.obs[step].data())
                .map(|(p, y)| 2.0 * (p - y) / OBS as f64)
                .collect());
            let d = self.dec.backward_step(&g);
            let d = d.data();
            let mut g_s = t(d[hd + ld..hd + ld + sd].to_vec());
            if let Some((pi, pe)) = &preds[step] {
                let win = step / K;
                let gi = t(pi
                    .data()
                    .iter()
                    .zip(&ep.int_win[win])
                    .map(|(p, y)| 2.0 * (p - y) / NI as f64)
                    .collect());
                let ge = t(pe
                    .data()
                    .iter()
                    .zip(&ep.ext_win[win])
                    .map(|(p, y)| 2.0 * (p - y) / NE as f64)
                    .collect());
                let bi = self.head_i.backward_step(&gi);
                let be = self.head_e.backward_step(&ge);
                g_s = g_s.add(&t(bi.data()[..sd].to_vec()));
                g_s = g_s.add(&t(be.data()[..sd].to_vec()));
            }
            let gm = self
                .m
                .step_backward(&t(d[..hd].to_vec()), &t(d[hd..hd + ld].to_vec()), &g_s);
            self.enc.backward_step(&gm.embed);
        }
        let mut params = self.enc.parameters_mut();
        params.extend(self.m.parameters_mut());
        params.extend(self.dec.parameters_mut());
        params.extend(self.head_i.parameters_mut());
        params.extend(self.head_e.parameters_mut());
        opt.step(&mut params);
    }

    /// Posterior-mean rollout: the slow latent in force at each scored window, and at run end.
    fn rollout(&mut self, ep: &Episode) -> (Vec<Vec<f64>>, Vec<f64>) {
        self.enc.reset();
        self.m.reset();
        let zero = |n: usize| Tensor::zeros(Shape::from_slice(&[n]));
        let (ef, es) = (zero(self.ld), zero(self.sd));
        let mut in_force = Vec::with_capacity(WINDOWS - 1);
        let mut end = Vec::new();
        for step in 0..T {
            let e = self.enc.forward_step(&ep.obs[step]);
            let out = self.m.step_with_eps(&ep.act[step], &e, &ef, &es);
            if step >= K && step % K == 0 {
                in_force.push(out.s.data().to_vec());
            }
            if step == T - 1 {
                end = out.s.data().to_vec();
            }
        }
        self.enc.reset();
        self.m.reset();
        (in_force, end)
    }
}

/// One window of evidence for the heads.
struct WinSample {
    s: Vec<f64>,
    a: [f64; ACT],
    int: [f64; NI],
    ext: [f64; NE],
}

fn head_mse(h: &mut Mlp<f64>, xs: &[WinSample], ablate: Option<(usize, f64)>, ext: bool) -> f64 {
    let mut sum = 0.0;
    for w in xs {
        let mut s = w.s.clone();
        if let Some((c, v)) = ablate {
            s[c] = v;
        }
        h.reset();
        let p = h.forward_step(&head_in(&s, &w.a));
        let y: &[f64] = if ext { &w.ext } else { &w.int };
        sum += p
            .data()
            .iter()
            .zip(y)
            .map(|(a, b)| (a - b).powi(2))
            .sum::<f64>()
            / y.len() as f64;
    }
    h.reset();
    sum / xs.len() as f64
}

fn target_var(xs: &[WinSample], ext: bool) -> f64 {
    let n = if ext { NE } else { NI };
    let mut total = 0.0;
    for c in 0..n {
        let v: Vec<f64> = xs
            .iter()
            .map(|w| if ext { w.ext[c] } else { w.int[c] })
            .collect();
        let m = v.iter().sum::<f64>() / v.len() as f64;
        total += v.iter().map(|x| (x - m).powi(2)).sum::<f64>() / v.len() as f64;
    }
    total / n as f64
}

fn median(v: &mut [f64]) -> f64 {
    v.sort_by(|a, b| a.total_cmp(b));
    let n = v.len();
    if n % 2 == 1 {
        v[n / 2]
    } else {
        0.5 * (v[n / 2 - 1] + v[n / 2])
    }
}

/// E0 §3: S_c = 1 / (1 + D_c). None when s_c = 0.
fn stability(x: &[f64], labels: &[usize], b: usize) -> Option<f64> {
    let mut sum = [0.0; MAX_B];
    let mut n = [0usize; MAX_B];
    for (v, &l) in x.iter().zip(labels) {
        sum[l] += v;
        n[l] += 1;
    }
    let mu: Vec<f64> = (0..b).map(|l| sum[l] / n[l] as f64).collect();
    let within: f64 = x
        .iter()
        .zip(labels)
        .map(|(v, &l)| (v - mu[l]).powi(2))
        .sum();
    let s2 = within / (x.len() - b) as f64;
    if s2 <= 1e-24 {
        return None;
    }
    let s = s2.sqrt();
    let mut d = Vec::with_capacity(b * (b - 1) / 2);
    for i in 0..b {
        for j in i + 1..b {
            d.push((mu[i] - mu[j]).abs() / s);
        }
    }
    Some(1.0 / (1.0 + median(&mut d)))
}

fn ranks(x: &[f64]) -> Vec<f64> {
    let mut idx: Vec<usize> = (0..x.len()).collect();
    idx.sort_by(|&a, &b| x[a].total_cmp(&x[b]));
    let mut r = vec![0.0; x.len()];
    let mut i = 0;
    while i < idx.len() {
        let mut j = i;
        while j + 1 < idx.len() && x[idx[j + 1]] == x[idx[i]] {
            j += 1;
        }
        for k in i..=j {
            r[idx[k]] = (i + j) as f64 / 2.0;
        }
        i = j + 1;
    }
    r
}

fn pearson(a: &[f64], b: &[f64]) -> f64 {
    let n = a.len() as f64;
    let (ma, mb) = (a.iter().sum::<f64>() / n, b.iter().sum::<f64>() / n);
    let (mut sab, mut saa, mut sbb) = (0.0, 0.0, 0.0);
    for (x, y) in a.iter().zip(b) {
        sab += (x - ma) * (y - mb);
        saa += (x - ma).powi(2);
        sbb += (y - mb).powi(2);
    }
    if saa <= 0.0 || sbb <= 0.0 {
        0.0
    } else {
        sab / (saa * sbb).sqrt()
    }
}

/// Amendment 3, steps 1-2. Returns the clusters at the best-silhouette cut, as
/// indices into the surviving components.
fn discover(columns: &[Vec<f64>]) -> Vec<Vec<usize>> {
    let n = columns.len();
    let rk: Vec<Vec<f64>> = columns.iter().map(|c| ranks(c)).collect();
    let mut dist = vec![vec![0.0; n]; n];
    for i in 0..n {
        for j in 0..n {
            dist[i][j] = 1.0 - pearson(&rk[i], &rk[j]).abs();
        }
    }
    let kmax = 10.min(n / 2);
    let mut clusters: Vec<Vec<usize>> = (0..n).map(|i| vec![i]).collect();
    let mut cuts: Vec<(usize, Vec<Vec<usize>>)> = Vec::new();
    while clusters.len() > 2 {
        let (mut best, mut pair) = (f64::INFINITY, (0, 1));
        for i in 0..clusters.len() {
            for j in i + 1..clusters.len() {
                let mut d = 0.0;
                for &a in &clusters[i] {
                    for &b in &clusters[j] {
                        d += dist[a][b];
                    }
                }
                d /= (clusters[i].len() * clusters[j].len()) as f64;
                if d < best {
                    best = d;
                    pair = (i, j);
                }
            }
        }
        let merged = clusters.remove(pair.1);
        clusters[pair.0].extend(merged);
        if clusters.len() <= kmax {
            cuts.push((clusters.len(), clusters.clone()));
        }
    }
    cuts.sort_by_key(|c| c.0);
    let silhouette = |cl: &Vec<Vec<usize>>| -> f64 {
        let mut total = 0.0;
        for (ci, c) in cl.iter().enumerate() {
            if c.len() == 1 {
                continue;
            }
            for &p in c {
                let a = c.iter().filter(|&&q| q != p).map(|&q| dist[p][q]).sum::<f64>()
                    / (c.len() - 1) as f64;
                let b = cl
                    .iter()
                    .enumerate()
                    .filter(|(cj, _)| *cj != ci)
                    .map(|(_, o)| o.iter().map(|&q| dist[p][q]).sum::<f64>() / o.len() as f64)
                    .fold(f64::INFINITY, f64::min);
                let m = a.max(b);
                if m > 0.0 {
                    total += (b - a) / m;
                }
            }
        }
        total / n as f64
    };
    let (mut best_s, mut best) = (f64::NEG_INFINITY, Vec::new());
    for (_, cl) in &cuts {
        let s = silhouette(cl);
        if s > best_s {
            best_s = s;
            best = cl.clone();
        }
    }
    best
}

fn ln_choose(n: usize, k: usize) -> f64 {
    (1..=k)
        .map(|i| ((n - k + i) as f64).ln() - (i as f64).ln())
        .sum()
}

/// One-sided Fisher exact: P(X >= k), X hypergeometric(pop, succ, draws).
fn fisher(pop: usize, succ: usize, draws: usize, k: usize) -> f64 {
    let denom = ln_choose(pop, draws);
    (k..=succ.min(draws))
        .filter(|x| draws - x <= pop - succ)
        .map(|x| (ln_choose(succ, x) + ln_choose(pop - succ, draws - x) - denom).exp())
        .sum::<f64>()
        .min(1.0)
}

#[derive(Clone)]
struct Job {
    cond: Cond,
    b: usize,
    steps: usize,
    seed: u64,
}

fn train(job: &Job) -> (Agent, World) {
    let world = World::new(job.seed, job.cond != Cond::NoShare);
    let mix = job.seed * 100_003 + (job.b as u64) * 101 + job.steps as u64;
    let mut agent = Agent::new(job.cond, mix);
    let mut opt = ModuleAdam::new(2e-3);
    let mut r = Rng::new(mix ^ 0x5eed);
    for _ in 0..job.steps {
        let b = (r.next_u64() % job.b as u64) as usize;
        let ep = episode(&world, b, &mut r);
        agent.train_step(&ep, &mut opt, &mut r);
    }
    (agent, world)
}

fn windows(agent: &mut Agent, world: &World, b: usize, r: &mut Rng) -> Vec<WinSample> {
    let mut out = Vec::new();
    for l in 0..b {
        for _ in 0..RUNS_PER_B {
            let ep = episode(world, l, r);
            let (force, _) = agent.rollout(&ep);
            for (i, s) in force.into_iter().enumerate() {
                let w = i + 1;
                out.push(WinSample {
                    s,
                    a: ep.act_win[w],
                    int: ep.int_win[w],
                    ext: ep.ext_win[w],
                });
            }
        }
    }
    out
}

fn fmt(v: Option<f64>) -> String {
    v.map_or("NaN".into(), |x| format!("{x:.6}"))
}

fn score(job: &Job) -> String {
    let (mut agent, world) = train(job);
    let mix = job.seed * 100_003 + (job.b as u64) * 101 + job.steps as u64;

    // Grouping set, disjoint from the scoring runs.
    let mut r = Rng::new(mix ^ 0xa77b);
    let samples = windows(&mut agent, &world, job.b, &mut r);
    let (vi, ve) = (target_var(&samples, false), target_var(&samples, true));
    let base_i = head_mse(&mut agent.head_i, &samples, None, false);
    let base_e = head_mse(&mut agent.head_e, &samples, None, true);
    let r2_i = 1.0 - base_i / vi;
    let r2_e = 1.0 - base_e / ve;
    const SELF: u8 = 1;
    const TASK: u8 = 2;
    let group: Vec<u8> = (0..agent.sd)
        .map(|c| {
            let mean = samples.iter().map(|w| w.s[c]).sum::<f64>() / samples.len() as f64;
            let ri = (head_mse(&mut agent.head_i, &samples, Some((c, mean)), false) - base_i) / vi;
            let rt = (head_mse(&mut agent.head_e, &samples, Some((c, mean)), true) - base_e) / ve;
            if ri.max(rt) < 0.01 {
                0
            } else if ri > rt {
                SELF
            } else {
                TASK
            }
        })
        .collect();

    // Scoring runs.
    let mut r = Rng::new(mix ^ 0x5c0e);
    let mut labels = Vec::new();
    let mut ends: Vec<Vec<f64>> = vec![Vec::new(); agent.sd];
    for l in 0..job.b {
        for _ in 0..RUNS_PER_B {
            let ep = episode(&world, l, &mut r);
            let (_, end) = agent.rollout(&ep);
            labels.push(l);
            for (c, v) in end.into_iter().enumerate() {
                ends[c].push(v);
            }
        }
    }

    // Survivors of E0's exclusions.
    let surv: Vec<usize> = (0..agent.sd)
        .filter(|&c| stability(&ends[c], &labels, job.b).is_some())
        .collect();
    let columns: Vec<Vec<f64>> = surv.iter().map(|&c| ends[c].clone()).collect();
    let gsurv: Vec<u8> = surv.iter().map(|&c| group[c]).collect();
    let n_self = gsurv.iter().filter(|&&g| g == SELF).count();
    let n_task = gsurv.iter().filter(|&&g| g == TASK).count();
    let n_other = gsurv.len() - n_self - n_task;

    let gap_of = |lab: &[usize]| -> (Option<f64>, f64, f64) {
        let s: Vec<f64> = columns
            .iter()
            .map(|c| stability(c, lab, job.b).unwrap_or(f64::NAN))
            .collect();
        let med = |want: u8| {
            let mut v: Vec<f64> = s
                .iter()
                .zip(&gsurv)
                .filter(|(_, g)| **g == want)
                .map(|(x, _)| *x)
                .collect();
            if v.is_empty() { f64::NAN } else { median(&mut v) }
        };
        let (a, b) = (med(SELF), med(TASK));
        (if a.is_nan() || b.is_nan() { None } else { Some(a - b) }, a, b)
    };
    let (delta, ms, mt) = gap_of(&labels);

    // Amendment 3.
    let s_obs: Vec<f64> = columns
        .iter()
        .map(|c| stability(c, &labels, job.b).unwrap())
        .collect();
    let core: Option<Vec<usize>> = (columns.len() >= 6)
        .then(|| discover(&columns))
        .and_then(|cl| {
            cl.into_iter()
                .filter(|c| c.len() >= 3)
                .map(|c| {
                    let mut v: Vec<f64> = c.iter().map(|&i| s_obs[i]).collect();
                    (median(&mut v), c)
                })
                .max_by(|a, b| a.0.total_cmp(&b.0))
                .map(|x| x.1)
        });
    let core_stat = |s: &[f64]| -> f64 {
        let c = core.as_ref().unwrap();
        let mut v: Vec<f64> = c.iter().map(|&i| s[i]).collect();
        median(&mut v)
    };

    // E0 §5 shuffle.
    let mut r = Rng::new(mix ^ 0x90ff);
    let mut lab = labels.clone();
    let mut null_gap = Vec::with_capacity(PERMS);
    let mut null_core = Vec::with_capacity(PERMS);
    for _ in 0..PERMS {
        for i in (1..lab.len()).rev() {
            let j = (r.next_u64() % (i as u64 + 1)) as usize;
            lab.swap(i, j);
        }
        if delta.is_some() {
            if let (Some(d), _, _) = gap_of(&lab) {
                null_gap.push(d);
            }
        }
        if core.is_some() {
            let s: Vec<f64> = columns
                .iter()
                .map(|c| stability(c, &lab, job.b).unwrap_or(0.0))
                .collect();
            null_core.push(core_stat(&s));
        }
    }
    let p99 = |v: &mut Vec<f64>| -> Option<f64> {
        if v.is_empty() {
            return None;
        }
        v.sort_by(|a, b| a.total_cmp(b));
        Some(v[((v.len() as f64 * 0.99) as usize).min(v.len() - 1)])
    };
    let null_mean = (!null_gap.is_empty())
        .then(|| null_gap.iter().sum::<f64>() / null_gap.len() as f64);
    let gap_p99 = p99(&mut null_gap);
    let beat = match (delta, gap_p99) {
        (Some(d), Some(p)) => (d > p) as u8,
        _ => 0,
    };

    let (mut core_n, mut stab, mut stab_p99, mut fisher_p, mut jaccard) =
        (0, None, None, None, None);
    let h4 = if columns.len() < 6 {
        "inconclusive"
    } else if let Some(c) = &core {
        core_n = c.len();
        let obs = core_stat(&s_obs);
        stab = Some(obs);
        stab_p99 = p99(&mut null_core);
        let k = c.iter().filter(|&&i| gsurv[i] == SELF).count();
        let f = fisher(columns.len(), n_self, c.len(), k);
        fisher_p = Some(f);
        let union = c.len() + n_self - k;
        jaccard = Some(if union == 0 { 0.0 } else { k as f64 / union as f64 });
        match obs > stab_p99.unwrap() {
            false => "no_core",
            true if f < 0.05 => "self_found",
            true => "not_ours",
        }
    } else {
        "no_core"
    };

    format!(
        "{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{:.4},{:.4}",
        job.cond.name(),
        job.b,
        job.steps,
        job.seed,
        columns.len(),
        n_self,
        n_task,
        n_other,
        fmt(delta),
        fmt((!ms.is_nan()).then_some(ms)),
        fmt((!mt.is_nan()).then_some(mt)),
        fmt(null_mean),
        fmt(gap_p99),
        beat,
        core_n,
        fmt(stab),
        fmt(stab_p99),
        fmt(fisher_p),
        format!("{},{}", fmt(jaccard), h4),
        r2_i,
        r2_e,
    )
}

const HEADER: &str = "cond,b,steps,seed,n_surv,n_self,n_task,n_other,delta,s_self,s_task,null_mean,null_p99,beat_p99,core_n,core_stat,core_p99,fisher_p,jaccard,h4,r2_int,r2_ext";

fn pilot() {
    for steps in [500, 2000, 4000, 8000] {
        let rows: Vec<String> = (9000..9004u64)
            .into_par_iter()
            .map(|seed| {
                let job = Job { cond: Cond::Main, b: 4, steps, seed };
                let (mut agent, world) = train(&job);
                let mut r = Rng::new(seed ^ 0xabc);
                let s = windows(&mut agent, &world, job.b, &mut r);
                let (vi, ve) = (target_var(&s, false), target_var(&s, true));
                let ri = 1.0 - head_mse(&mut agent.head_i, &s, None, false) / vi;
                let re = 1.0 - head_mse(&mut agent.head_e, &s, None, true) / ve;
                format!("seed {seed}: r2_int {ri:.3} r2_ext {re:.3} var_int {vi:.3} var_ext {ve:.3}")
            })
            .collect();
        println!("steps {steps}");
        rows.iter().for_each(|r| println!("  {r}"));
    }
}

fn run(path: &str) {
    let mut jobs = Vec::new();
    for seed in 1000..1020u64 {
        for b in 2..=MAX_B {
            for steps in [0, 500, 1000, 2000, 4000, 8000] {
                jobs.push(Job { cond: Cond::Main, b, steps, seed });
            }
            for cond in [Cond::NoShare, Cond::Unlimited] {
                jobs.push(Job { cond, b, steps: 4000, seed });
            }
        }
    }
    let total = jobs.len();
    let done = AtomicUsize::new(0);
    let rows: Vec<String> = jobs
        .par_iter()
        .map(|j| {
            let row = score(j);
            let n = done.fetch_add(1, Ordering::Relaxed) + 1;
            if n % 25 == 0 {
                eprintln!("{n}/{total}");
            }
            row
        })
        .collect();
    let mut s = String::from(HEADER);
    s.push('\n');
    for r in rows {
        s.push_str(&r);
        s.push('\n');
    }
    std::fs::write(path, s).expect("write csv");
}

struct Row {
    cond: String,
    b: usize,
    steps: usize,
    seed: u64,
    delta: f64,
    null_mean: f64,
    beat: u8,
    n_self: f64,
    n_task: f64,
    h4: String,
    r2_i: f64,
    r2_e: f64,
}

fn slope(pts: &[(f64, f64)]) -> f64 {
    let n = pts.len() as f64;
    let (mx, my) = (
        pts.iter().map(|p| p.0).sum::<f64>() / n,
        pts.iter().map(|p| p.1).sum::<f64>() / n,
    );
    let (mut sxy, mut sxx) = (0.0, 0.0);
    for (x, y) in pts {
        sxy += (x - mx) * (y - my);
        sxx += (x - mx).powi(2);
    }
    if sxx > 0.0 { sxy / sxx } else { f64::NAN }
}

/// Paired bootstrap over seeds of a per-seed-set statistic.
fn boot(seeds: &[u64], f: &dyn Fn(&[u64]) -> f64) -> (f64, f64, f64) {
    let point = f(seeds);
    let mut r = Rng::new(424242);
    let mut v: Vec<f64> = (0..PERMS)
        .map(|_| {
            let s: Vec<u64> = (0..seeds.len())
                .map(|_| seeds[(r.next_u64() % seeds.len() as u64) as usize])
                .collect();
            f(&s)
        })
        .filter(|x| x.is_finite())
        .collect();
    v.sort_by(|a, b| a.total_cmp(b));
    let at = |q: f64| v[((v.len() as f64 * q) as usize).min(v.len() - 1)];
    (point, at(0.025), at(0.975))
}

fn summary(path: &str) {
    let text = std::fs::read_to_string(path).expect("read csv");
    let rows: Vec<Row> = text
        .lines()
        .skip(1)
        .map(|l| {
            let c: Vec<&str> = l.split(',').collect();
            Row {
                cond: c[0].into(),
                b: c[1].parse().unwrap(),
                steps: c[2].parse().unwrap(),
                seed: c[3].parse().unwrap(),
                n_self: c[5].parse().unwrap(),
                n_task: c[6].parse().unwrap(),
                delta: c[8].parse().unwrap(),
                null_mean: c[11].parse().unwrap(),
                beat: c[13].parse().unwrap(),
                h4: c[19].into(),
                r2_i: c[20].parse().unwrap(),
                r2_e: c[21].parse().unwrap(),
            }
        })
        .collect();
    let seeds: Vec<u64> = (1000..1020).collect();

    let series = |cond: &str, steps: usize, null: bool, sd: &[u64]| -> Vec<(f64, f64)> {
        let mut p = Vec::new();
        for s in sd {
            for r in rows.iter().filter(|r| r.cond == cond && r.steps == steps && r.seed == *s) {
                let y = if null { r.null_mean } else { r.delta };
                if y.is_finite() {
                    p.push(((r.b as f64).ln(), y));
                }
            }
        }
        p
    };
    let mut out = String::new();

    let table = |out: &mut String, cond: &str, steps: usize| {
        writeln!(out, "\n{cond} steps={steps}\n  B  defined  Delta(mean sem)  null   beat_p99  n_self n_task r2_int r2_ext  h4(self/notours/none/inc)").unwrap();
        for b in 2..=MAX_B {
            let c: Vec<&Row> = rows.iter().filter(|r| r.cond == cond && r.steps == steps && r.b == b).collect();
            let d: Vec<f64> = c.iter().map(|r| r.delta).filter(|x| x.is_finite()).collect();
            let n = d.len() as f64;
            let m = d.iter().sum::<f64>() / n;
            let sem = (d.iter().map(|x| (x - m).powi(2)).sum::<f64>() / (n - 1.0).max(1.0) / n).sqrt();
            let avg = |f: &dyn Fn(&Row) -> f64| c.iter().map(|r| f(r)).filter(|x| x.is_finite()).sum::<f64>() / c.iter().filter(|r| f(r).is_finite()).count().max(1) as f64;
            let h = |s: &str| c.iter().filter(|r| r.h4 == s).count();
            writeln!(out, "  {b}  {:>2}/{}  {m:+.4} {sem:.4}  {:+.4}  {:>2}  {:.1} {:.1}  {:.3} {:.3}  {}/{}/{}/{}",
                d.len(), c.len(), avg(&|r| r.null_mean),
                c.iter().filter(|r| r.beat == 1).count(),
                avg(&|r| r.n_self), avg(&|r| r.n_task), avg(&|r| r.r2_i), avg(&|r| r.r2_e),
                h("self_found"), h("not_ours"), h("no_core"), h("inconclusive")).unwrap();
        }
    };
    for steps in [0, 500, 1000, 2000, 4000, 8000] {
        table(&mut out, "main", steps);
    }
    table(&mut out, "noshare", 4000);
    table(&mut out, "unlimited", 4000);

    writeln!(out, "\nvariety slope, Delta on ln B (point [95%]), main by steps").unwrap();
    for steps in [0, 500, 1000, 2000, 4000, 8000] {
        let (p, l, h) = boot(&seeds, &|s| slope(&series("main", steps, false, s)));
        writeln!(out, "  steps {steps:>5}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\noperating-time slope, Delta on log2 steps (steps>=500), main by B").unwrap();
    for b in 2..=MAX_B {
        let f = |s: &[u64]| {
            let mut p = Vec::new();
            for sd in s {
                for r in rows.iter().filter(|r| r.cond == "main" && r.b == b && r.seed == *sd && r.steps >= 500 && r.delta.is_finite()) {
                    p.push(((r.steps as f64).log2(), r.delta));
                }
            }
            slope(&p)
        };
        let (p, l, h) = boot(&seeds, &f);
        writeln!(out, "  B {b}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }

    writeln!(out, "\npre-stated bar at steps=4000").unwrap();
    let s4 = 4000;
    let mainslope = |s: &[u64]| slope(&series("main", s4, false, s));
    let tests: Vec<(&str, Box<dyn Fn(&[u64]) -> f64 + '_>)> = vec![
        ("P1 main", Box::new(mainslope)),
        ("P2 main-noshare", Box::new(move |s: &[u64]| mainslope(s) - slope(&series("noshare", s4, false, s)))),
        ("P3 main-unlimited", Box::new(move |s: &[u64]| mainslope(s) - slope(&series("unlimited", s4, false, s)))),
        ("P4 main-shuffled", Box::new(move |s: &[u64]| mainslope(s) - slope(&series("main", s4, true, s)))),
    ];
    let mut all = true;
    for (name, f) in &tests {
        let (p, l, h) = boot(&seeds, f.as_ref());
        all &= l > 0.0;
        writeln!(out, "  {name}: {p:+.4} [{l:+.4}, {h:+.4}] {}", if l > 0.0 { "PASS" } else { "FAIL" }).unwrap();
    }
    for (name, c, null) in [("noshare slope", "noshare", false), ("unlimited slope", "unlimited", false), ("shuffled-mean slope", "main", true)] {
        let (p, l, h) = boot(&seeds, &|s| slope(&series(c, s4, null, s)));
        writeln!(out, "  {name}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\nVERDICT: {}", if all { "all four hold" } else { "bar not met" }).unwrap();
    print!("{out}");
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    match args.get(1).map(String::as_str) {
        Some("pilot") => pilot(),
        Some("run") => run(&args[2]),
        Some("summary") => summary(&args[2]),
        _ => eprintln!("selfgap pilot | run out.csv | summary out.csv"),
    }
}
