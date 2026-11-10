//! Self-gap toy: does the E0 stability gap grow with behavior variety?
//!
//! Pre-stated in muni `paper/ipse/data/selfgap/PREREG.md` (part 1) and
//! `PREREG-scale.md` (part 2), each committed before its scored run. Trains the
//! real `Mtrssm` on a synthetic world in which interoceptive dynamics are shared
//! across behaviors, then scores it with E0's statistics (§3, amendments 2, 3).
//!
//!     selfgap pilot                       # part 1 pilot: head R^2 only
//!     selfgap run out.csv                 # part 1 grid and controls
//!     selfgap summary out.csv             # part 1 slopes and verdict
//!     selfgap pilot2                      # part 2 pilot: timing and head R^2
//!     selfgap scale out.csv               # part 2 sweeps
//!     selfgap scale-summary out.csv       # part 2 tables and verdict
//!     selfgap one main 3 500 1000         # one part 1 row, for checking

use ipse_world::{BoundaryMode, Clock, Mlp, Mtrssm, MtrssmConfig, RssmConfig};
use rayon::prelude::*;
use std::fmt::Write as _;
use std::io::Write as _;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};
use tang_tensor::{Shape, Tensor};
use tang_train::{Module, ModuleAdam, Optimizer, Rng};

const T: usize = 48;
const K: usize = 16;
const NE: usize = 14;
const ACT: usize = 2;
const WINDOWS: usize = T / K;
const MAX_B: usize = 32;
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

/// Body size, latent size and interoceptive precision. `base()` is part 1.
#[derive(Clone, Copy)]
struct Spec {
    p: usize,
    sd: usize,
    lambda: f64,
}

impl Spec {
    fn base() -> Self {
        Spec { p: 2, sd: 8, lambda: 1.0 }
    }
    fn ni(&self) -> usize {
        3.max(self.p / 2)
    }
}

struct World {
    load: Vec<[f64; ACT]>,
    a: Vec<Vec<[f64; ACT]>>,
    /// Gain and offset read-outs of the body state, `[behavior][channel][k]`.
    g: Vec<Vec<Vec<f64>>>,
    c: Vec<Vec<Vec<f64>>>,
    w: Vec<[[f64; NE]; 2]>,
    m: Vec<[f64; 2]>,
    shared: bool,
    ni: usize,
    ph: usize,
}

impl World {
    /// Everything per behavior is drawn up front, so a world with B behaviors is
    /// a prefix of the world with B + 1. Whatever part 1 did not have is drawn
    /// from a second stream, so `Spec::base()` reproduces part 1 exactly.
    fn new(seed: u64, shared: bool, spec: Spec) -> Self {
        let mut r = Rng::new(seed.wrapping_mul(7919).wrapping_add(11));
        let mut r2 = Rng::new(seed.wrapping_mul(104_729).wrapping_add(77));
        let (ni, ph) = (spec.ni(), spec.p / 2);
        let mut w = World {
            load: Vec::new(),
            a: Vec::new(),
            g: Vec::new(),
            c: Vec::new(),
            w: Vec::new(),
            m: Vec::new(),
            shared,
            ni,
            ph,
        };
        for _ in 0..MAX_B {
            w.load.push([r.normal(), r.normal()]);
            let mut a = Vec::with_capacity(ni);
            for _ in 0..3 {
                a.push([0.7 * r.normal(), 0.7 * r.normal()]);
            }
            for _ in 3..ni {
                a.push([0.7 * r2.normal(), 0.7 * r2.normal()]);
            }
            let mut c0: Vec<f64> = (0..3).map(|_| 0.5 * r.normal()).collect();
            for _ in 3..ni {
                c0.push(0.5 * r2.normal());
            }
            w.m.push([r.normal(), r.normal()]);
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
            w.w.push([u, v]);
            let mut g = Vec::with_capacity(ni);
            let mut c = Vec::with_capacity(ni);
            for &ci in c0.iter() {
                let mut gr = vec![1.0];
                let mut cr = vec![ci];
                for _ in 1..ph {
                    gr.push(r2.normal());
                    cr.push(0.5 * r2.normal());
                }
                g.push(gr);
                c.push(cr);
            }
            w.a.push(a);
            w.g.push(g);
            w.c.push(c);
        }
        w
    }
}

struct Episode {
    obs: Vec<Tensor<f64>>,
    act: Vec<Tensor<f64>>,
    act_win: Vec<[f64; ACT]>,
    int_win: Vec<Vec<f64>>,
    ext_win: Vec<[f64; NE]>,
}

fn episode(w: &World, b: usize, r: &mut Rng) -> Episode {
    let body = if w.shared { 0 } else { b };
    let (ni, ph) = (w.ni, w.ph);
    let theta: Vec<f64> = (0..2 * ph).map(|_| r.normal()).collect();
    let u = [r.normal(), r.normal()];
    let phase = r.next_f64() * std::f64::consts::TAU;
    let scale = 1.0 / (ph as f64).sqrt();
    let gain: Vec<f64> = (0..ni)
        .map(|i| scale * (0..ph).map(|k| w.g[body][i][k] * theta[k]).sum::<f64>())
        .collect();
    let off: Vec<f64> = (0..ni)
        .map(|i| scale * (0..ph).map(|k| w.c[body][i][k] * theta[ph + k]).sum::<f64>())
        .collect();
    let mut y = w.load[b];
    let (mut obs, mut act) = (Vec::with_capacity(T), Vec::with_capacity(T));
    let mut act_win = vec![[0.0; ACT]; WINDOWS];
    let mut int_win = vec![vec![0.0; ni]; WINDOWS];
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
        let mut o = Vec::with_capacity(ni + NE);
        for i in 0..ni {
            let ay = w.a[body][i][0] * y[0] + w.a[body][i][1] * y[1];
            o.push(ay * (1.0 + 0.5 * gain[i]) + off[i] + 0.05 * r.normal());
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
        for i in 0..ni {
            int_win[win][i] += o[i] / K as f64;
        }
        for i in 0..NE {
            ext_win[win][i] += o[ni + i] / K as f64;
        }
        obs.push(t(o));
        act.push(t(a.to_vec()));
    }
    Episode { obs, act, act_win, int_win, ext_win }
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
    ni: usize,
    lambda: f64,
}

fn head_in(s: &[f64], a: &[f64; ACT]) -> Tensor<f64> {
    let mut v = s.to_vec();
    v.extend_from_slice(a);
    t(v)
}

impl Agent {
    fn new(cond: Cond, spec: Spec, seed: u64) -> Self {
        let (sd, beta_slow, fb_slow) = match cond {
            Cond::Unlimited => (32, 0.0, 0.0),
            _ => (spec.sd, 0.01, 0.02),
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
        let ni = spec.ni();
        let obs = ni + NE;
        Agent {
            enc: Mlp::new(&[obs, 32, cfg.fast.embed_dim], seed + 1),
            m: Mtrssm::new(cfg, seed + 2),
            dec: Mlp::new(&[hd + ld + sd, 32, obs], seed + 3),
            head_i: Mlp::new(&[sd + ACT, 32, ni], seed + 4),
            head_e: Mlp::new(&[sd + ACT, 32, NE], seed + 5),
            sd,
            hd,
            ld,
            ni,
            lambda: spec.lambda,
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

        let (hd, ld, sd, ni, lam) = (self.hd, self.ld, self.sd, self.ni, self.lambda);
        let obs_n = (ni + NE) as f64;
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
                (self.head_i.forward_step(&x), self.head_e.forward_step(&x))
            }));
        }
        for step in (0..T).rev() {
            let g = t(recons[step]
                .data()
                .iter()
                .zip(ep.obs[step].data())
                .enumerate()
                .map(|(i, (p, y))| {
                    let g = 2.0 * (p - y) / obs_n;
                    if i < ni { g * lam } else { g }
                })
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
                    .map(|(p, y)| 2.0 * (p - y) / ni as f64 * lam)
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
    int: Vec<f64>,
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
    let n = if ext { NE } else { xs[0].int.len() };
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
    tag: &'static str,
    cond: Cond,
    b: usize,
    spec: Spec,
    /// Training lengths to score at, ascending. One agent is trained to the last.
    ckpts: Vec<usize>,
    seed: u64,
}

impl Job {
    fn first(cond: Cond, b: usize, steps: usize, seed: u64) -> Self {
        Job { tag: "first", cond, b, spec: Spec::base(), ckpts: vec![steps], seed }
    }

    /// The seed mix. For `Spec::base()` it is part 1's.
    fn mix(&self) -> u64 {
        let total = *self.ckpts.last().unwrap() as u64;
        let lc = ((self.spec.lambda.log2().round() as i64 + 2) as u64) ^ 2;
        self.seed * 100_003
            + (self.b as u64) * 101
            + total
            + (self.spec.p as u64 - 2) * 1_000_003
            + lc * 17_000_023
    }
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
                    int: ep.int_win[w].clone(),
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

/// Train one agent, scoring it at each checkpoint.
fn run_job(job: &Job) -> Vec<String> {
    let world = World::new(job.seed, job.cond != Cond::NoShare, job.spec);
    let mix = job.mix();
    let mut agent = Agent::new(job.cond, job.spec, mix);
    let mut opt = ModuleAdam::new(2e-3);
    let mut r = Rng::new(mix ^ 0x5eed);
    let total = *job.ckpts.last().unwrap();
    let mut done = 0;
    let mut rows = Vec::new();
    for &ck in &job.ckpts {
        for _ in done..ck {
            let b = (r.next_u64() % job.b as u64) as usize;
            let ep = episode(&world, b, &mut r);
            agent.train_step(&ep, &mut opt, &mut r);
        }
        done = ck;
        rows.push(score(&mut agent, &world, job, ck, mix + (total - ck) as u64));
    }
    rows
}

fn score(agent: &mut Agent, world: &World, job: &Job, ck: usize, mix: u64) -> String {
    // Grouping set, disjoint from the scoring runs.
    let mut r = Rng::new(mix ^ 0xa77b);
    let samples = windows(agent, world, job.b, &mut r);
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
            let ep = episode(world, l, &mut r);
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
        "{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{:.4},{:.4}",
        job.tag,
        job.spec.p,
        agent.sd,
        job.spec.lambda,
        job.cond.name(),
        job.b,
        ck,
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
        fmt(jaccard),
        h4,
        r2_i,
        r2_e,
    )
}

const HEADER: &str = "sweep,p,sd,lambda,cond,b,steps,seed,n_surv,n_self,n_task,n_other,delta,s_self,s_task,null_mean,null_p99,beat_p99,core_n,core_stat,core_p99,fisher_p,jaccard,h4,r2_int,r2_ext";

fn head_r2(agent: &mut Agent, world: &World, b: usize, seed: u64) -> (f64, f64) {
    let mut r = Rng::new(seed ^ 0xabc);
    let s = windows(agent, world, b, &mut r);
    let (vi, ve) = (target_var(&s, false), target_var(&s, true));
    (
        1.0 - head_mse(&mut agent.head_i, &s, None, false) / vi,
        1.0 - head_mse(&mut agent.head_e, &s, None, true) / ve,
    )
}

fn train_only(job: &Job) -> (Agent, World) {
    let world = World::new(job.seed, job.cond != Cond::NoShare, job.spec);
    let mix = job.mix();
    let mut agent = Agent::new(job.cond, job.spec, mix);
    let mut opt = ModuleAdam::new(2e-3);
    let mut r = Rng::new(mix ^ 0x5eed);
    for _ in 0..*job.ckpts.last().unwrap() {
        let b = (r.next_u64() % job.b as u64) as usize;
        let ep = episode(&world, b, &mut r);
        agent.train_step(&ep, &mut opt, &mut r);
    }
    (agent, world)
}

fn pilot() {
    for steps in [500, 2000, 4000, 8000] {
        let rows: Vec<String> = (9000..9004u64)
            .into_par_iter()
            .map(|seed| {
                let job = Job::first(Cond::Main, 4, steps, seed);
                let (mut agent, world) = train_only(&job);
                let (ri, re) = head_r2(&mut agent, &world, job.b, seed);
                format!("seed {seed}: r2_int {ri:.3} r2_ext {re:.3}")
            })
            .collect();
        println!("steps {steps}");
        rows.iter().for_each(|r| println!("  {r}"));
    }
}

fn pilot2() {
    let cases: Vec<(usize, usize, f64)> = vec![
        (2, 32, 1.0),
        (8, 8, 1.0),
        (16, 32, 1.0),
        (2, 4, 0.25),
        (2, 4, 4.0),
    ];
    let rows: Vec<String> = cases
        .par_iter()
        .flat_map(|&(p, b, lambda)| {
            (9000..9002u64).into_par_iter().map(move |seed| {
                let job = Job {
                    tag: "pilot",
                    cond: Cond::Main,
                    b,
                    spec: Spec { p, sd: p + 6, lambda },
                    ckpts: vec![3000],
                    seed,
                };
                let t0 = std::time::Instant::now();
                let (mut agent, world) = train_only(&job);
                let ms = t0.elapsed().as_secs_f64() * 1000.0 / 3000.0;
                let (ri, re) = head_r2(&mut agent, &world, b, seed);
                format!("P {p:>2} B {b:>2} lambda {lambda}: seed {seed} r2_int {ri:.3} r2_ext {re:.3} {ms:.2} ms/step")
            })
        })
        .collect();
    rows.iter().for_each(|r| println!("{r}"));
}

fn first_jobs() -> Vec<Job> {
    let mut jobs = Vec::new();
    for seed in 1000..1020u64 {
        for b in 2..=7 {
            for steps in [0, 500, 1000, 2000, 4000, 8000] {
                jobs.push(Job::first(Cond::Main, b, steps, seed));
            }
            for cond in [Cond::NoShare, Cond::Unlimited] {
                jobs.push(Job::first(cond, b, 4000, seed));
            }
        }
    }
    jobs
}

fn scale_jobs() -> Vec<Job> {
    let mut jobs = Vec::new();
    for seed in 2000..2020u64 {
        for b in [2, 4, 8, 16, 32] {
            jobs.push(Job {
                tag: "overload",
                cond: Cond::Main,
                b,
                spec: Spec::base(),
                ckpts: vec![4000, 10_000, 30_000, 100_000],
                seed,
            });
            for p in [8, 16] {
                jobs.push(Job {
                    tag: "body",
                    cond: Cond::Main,
                    b,
                    spec: Spec { p, sd: p + 6, lambda: 1.0 },
                    ckpts: vec![4000, 30_000],
                    seed,
                });
            }
        }
        for b in [2, 4, 7] {
            for lambda in [0.25, 0.5, 1.0, 2.0, 4.0] {
                jobs.push(Job {
                    tag: "precision",
                    cond: Cond::Main,
                    b,
                    spec: Spec { p: 2, sd: 8, lambda },
                    ckpts: vec![4000],
                    seed,
                });
            }
        }
    }
    jobs.sort_by_key(|j| std::cmp::Reverse(*j.ckpts.last().unwrap()));
    jobs
}

/// Part 3: the part 1 controls at part 2's longest training, on part 2's seeds.
fn control_jobs() -> Vec<Job> {
    let mut jobs = Vec::new();
    for seed in 2000..2020u64 {
        for b in [2, 4, 8, 16, 32] {
            for cond in [Cond::Unlimited, Cond::NoShare] {
                jobs.push(Job {
                    tag: "controls",
                    cond,
                    b,
                    spec: Spec::base(),
                    ckpts: vec![4000, 100_000],
                    seed,
                });
            }
        }
    }
    jobs
}

fn controls_summary(scale: &str, controls: &str) {
    let mut rows = load(scale);
    rows.retain(|r| r.sweep == "overload");
    rows.extend(load(controls));
    let seeds: Vec<u64> = (2000..2020).collect();
    let mut out = String::new();
    for cond in ["main", "noshare", "unlimited"] {
        for steps in [4000, 100_000] {
            writeln!(out, "\n{cond} steps={steps}\n   B  {COLS}").unwrap();
            for b in [2usize, 4, 8, 16, 32] {
                let c: Vec<&Row> = rows
                    .iter()
                    .filter(|r| r.cond == cond && r.steps == steps && r.b == b)
                    .collect();
                cell_line(&mut out, &format!("{b:>2}"), &c);
            }
        }
    }
    let series = |cond: &'static str, steps: usize, null: bool, min_b: usize| {
        let rows = &rows;
        move |s: &[u64]| {
            let mut p = Vec::new();
            for sd in s {
                for r in rows.iter().filter(|r| {
                    r.cond == cond && r.steps == steps && r.seed == *sd && r.b >= min_b
                }) {
                    let y = if null { r.null_mean } else { r.delta };
                    if y.is_finite() {
                        p.push(((r.b as f64).ln(), y));
                    }
                }
            }
            slope(&p)
        }
    };
    for steps in [4000, 100_000] {
        writeln!(out, "\nslopes of Delta on ln B at {steps} (point [95%])").unwrap();
        for cond in ["main", "noshare", "unlimited"] {
            let (p, l, h) = boot(&seeds, 0.05, &series(cond, steps, false, 2));
            writeln!(out, "  {cond}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
        }
        let (p, l, h) = boot(&seeds, 0.05, &series("main", steps, true, 2));
        writeln!(out, "  shuffled-mean: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\npre-stated bar at 100000").unwrap();
    let s = 100_000;
    let main = series("main", s, false, 2);
    let (ns, un, sh) = (
        series("noshare", s, false, 2),
        series("unlimited", s, false, 2),
        series("main", s, true, 2),
    );
    let tests: Vec<(&str, Box<dyn Fn(&[u64]) -> f64 + '_>)> = vec![
        ("C1 main-noshare", Box::new(|x: &[u64]| main(x) - ns(x))),
        ("C2 main-unlimited", Box::new(|x: &[u64]| main(x) - un(x))),
        ("C3 main-shuffled", Box::new(|x: &[u64]| main(x) - sh(x))),
    ];
    for (name, f) in &tests {
        let (p, l, h) = boot(&seeds, 0.05, f.as_ref());
        writeln!(out, "  {name}: {p:+.4} [{l:+.4}, {h:+.4}] {}", if l > 0.0 { "PASS" } else { "FAIL" }).unwrap();
    }
    writeln!(out, "\npost hoc, B = 2 left out, at 100000").unwrap();
    for cond in ["main", "noshare", "unlimited"] {
        let (p, l, h) = boot(&seeds, 0.05, &series(cond, s, false, 4));
        writeln!(out, "  {cond}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    let (m4, n4) = (series("main", s, false, 4), series("noshare", s, false, 4));
    let (p, l, h) = boot(&seeds, 0.05, &|x| m4(x) - n4(x));
    writeln!(out, "  main-noshare: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    writeln!(out, "\npooled level over B at 100000, mean Delta (point [95%])").unwrap();
    for cond in ["main", "noshare", "unlimited"] {
        let rows = &rows;
        let f = move |x: &[u64]| {
            let v: Vec<f64> = x
                .iter()
                .flat_map(|sd| {
                    rows.iter()
                        .filter(move |r| r.cond == cond && r.steps == s && r.seed == *sd)
                        .map(|r| r.delta)
                })
                .filter(|d| d.is_finite())
                .collect();
            v.iter().sum::<f64>() / v.len() as f64
        };
        let (p, l, h) = boot(&seeds, 0.05, &f);
        writeln!(out, "  {cond}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    print!("{out}");
}

/// Rows are appended as each agent finishes, so a crash loses only what is in flight.
fn run(path: &str, jobs: Vec<Job>) {
    let mut f = std::fs::File::create(path).expect("create csv");
    writeln!(f, "{HEADER}").unwrap();
    let f = Mutex::new(f);
    let total = jobs.len();
    let done = AtomicUsize::new(0);
    jobs.par_iter().for_each(|j| {
        let rows = run_job(j);
        let mut f = f.lock().unwrap();
        for r in rows {
            writeln!(f, "{r}").unwrap();
        }
        f.flush().unwrap();
        let n = done.fetch_add(1, Ordering::Relaxed) + 1;
        eprintln!("{n}/{total}");
    });
}

struct Row {
    sweep: String,
    p: usize,
    lambda: f64,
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

/// Reads either layout: part 1's CSV has no sweep, p, sd or lambda columns.
fn load(path: &str) -> Vec<Row> {
    let text = std::fs::read_to_string(path).expect("read csv");
    let mut lines = text.lines();
    let head: Vec<&str> = lines.next().expect("header").split(',').collect();
    let ix = |n: &str| head.iter().position(|h| *h == n);
    let need = |n: &str| ix(n).unwrap_or_else(|| panic!("no column {n}"));
    let (isw, ip, il) = (ix("sweep"), ix("p"), ix("lambda"));
    let (ic, ib, ist, isd) = (need("cond"), need("b"), need("steps"), need("seed"));
    let (ins, int, idl, inm) = (need("n_self"), need("n_task"), need("delta"), need("null_mean"));
    let (ibt, ih, iri, ire) = (need("beat_p99"), need("h4"), need("r2_int"), need("r2_ext"));
    lines
        .filter(|l| !l.is_empty())
        .map(|l| {
            let c: Vec<&str> = l.split(',').collect();
            Row {
                sweep: isw.map_or("first".into(), |i| c[i].into()),
                p: ip.map_or(2, |i| c[i].parse().unwrap()),
                lambda: il.map_or(1.0, |i| c[i].parse().unwrap()),
                cond: c[ic].into(),
                b: c[ib].parse().unwrap(),
                steps: c[ist].parse().unwrap(),
                seed: c[isd].parse().unwrap(),
                n_self: c[ins].parse().unwrap(),
                n_task: c[int].parse().unwrap(),
                delta: c[idl].parse().unwrap(),
                null_mean: c[inm].parse().unwrap(),
                beat: c[ibt].parse().unwrap(),
                h4: c[ih].into(),
                r2_i: c[iri].parse().unwrap(),
                r2_e: c[ire].parse().unwrap(),
            }
        })
        .collect()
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

/// Paired bootstrap over seeds of a per-seed-set statistic, two-sided level `1 - alpha`.
fn boot(seeds: &[u64], alpha: f64, f: &dyn Fn(&[u64]) -> f64) -> (f64, f64, f64) {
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
    (point, at(alpha / 2.0), at(1.0 - alpha / 2.0))
}

/// One table line for a cell.
fn cell_line(out: &mut String, label: &str, c: &[&Row]) {
    let d: Vec<f64> = c.iter().map(|r| r.delta).filter(|x| x.is_finite()).collect();
    let n = d.len() as f64;
    let m = d.iter().sum::<f64>() / n;
    let sem = (d.iter().map(|x| (x - m).powi(2)).sum::<f64>() / (n - 1.0).max(1.0) / n).sqrt();
    let avg = |f: &dyn Fn(&Row) -> f64| {
        c.iter().map(|r| f(r)).filter(|x| x.is_finite()).sum::<f64>()
            / c.iter().filter(|r| f(r).is_finite()).count().max(1) as f64
    };
    let h = |s: &str| c.iter().filter(|r| r.h4 == s).count();
    writeln!(
        out,
        "  {label}  {:>2}/{}  {m:+.4} {sem:.4}  {:+.4}  {:>2}  {:.1} {:.1}  {:.3} {:.3}  {}/{}/{}/{}",
        d.len(),
        c.len(),
        avg(&|r| r.null_mean),
        c.iter().filter(|r| r.beat == 1).count(),
        avg(&|r| r.n_self),
        avg(&|r| r.n_task),
        avg(&|r| r.r2_i),
        avg(&|r| r.r2_e),
        h("self_found"),
        h("not_ours"),
        h("no_core"),
        h("inconclusive")
    )
    .unwrap();
}

const COLS: &str = "defined  Delta(mean sem)  null   beat_p99  n_self n_task r2_int r2_ext  h4(self/notours/none/inc)";

fn summary(path: &str) {
    let rows = load(path);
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
        writeln!(out, "\n{cond} steps={steps}\n  B  {COLS}").unwrap();
        for b in 2..=7 {
            let c: Vec<&Row> = rows
                .iter()
                .filter(|r| r.cond == cond && r.steps == steps && r.b == b)
                .collect();
            cell_line(out, &format!("{b}"), &c);
        }
    };
    for steps in [0, 500, 1000, 2000, 4000, 8000] {
        table(&mut out, "main", steps);
    }
    table(&mut out, "noshare", 4000);
    table(&mut out, "unlimited", 4000);

    writeln!(out, "\nvariety slope, Delta on ln B (point [95%]), main by steps").unwrap();
    for steps in [0, 500, 1000, 2000, 4000, 8000] {
        let (p, l, h) = boot(&seeds, 0.05, &|s| slope(&series("main", steps, false, s)));
        writeln!(out, "  steps {steps:>5}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\noperating-time slope, Delta on log2 steps (steps>=500), main by B").unwrap();
    for b in 2..=7 {
        let f = |s: &[u64]| {
            let mut p = Vec::new();
            for sd in s {
                for r in rows.iter().filter(|r| {
                    r.cond == "main" && r.b == b && r.seed == *sd && r.steps >= 500 && r.delta.is_finite()
                }) {
                    p.push(((r.steps as f64).log2(), r.delta));
                }
            }
            slope(&p)
        };
        let (p, l, h) = boot(&seeds, 0.05, &f);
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
        let (p, l, h) = boot(&seeds, 0.05, f.as_ref());
        all &= l > 0.0;
        writeln!(out, "  {name}: {p:+.4} [{l:+.4}, {h:+.4}] {}", if l > 0.0 { "PASS" } else { "FAIL" }).unwrap();
    }
    for (name, c, null) in [
        ("noshare slope", "noshare", false),
        ("unlimited slope", "unlimited", false),
        ("shuffled-mean slope", "main", true),
    ] {
        let (p, l, h) = boot(&seeds, 0.05, &|s| slope(&series(c, s4, null, s)));
        writeln!(out, "  {name}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\nVERDICT: {}", if all { "all four hold" } else { "bar not met" }).unwrap();
    print!("{out}");
}

fn scale_summary(path: &str) {
    let rows = load(path);
    let seeds: Vec<u64> = (2000..2020).collect();
    let bs = [2usize, 4, 8, 16, 32];
    let mut out = String::new();

    for steps in [4000, 10_000, 30_000, 100_000] {
        writeln!(out, "\noverload P=2 sd=8 steps={steps}\n   B  {COLS}").unwrap();
        for b in bs {
            let c: Vec<&Row> = rows
                .iter()
                .filter(|r| r.sweep == "overload" && r.steps == steps && r.b == b)
                .collect();
            cell_line(&mut out, &format!("{b:>2}"), &c);
        }
    }
    for p in [8, 16] {
        for steps in [4000, 30_000] {
            writeln!(out, "\nbody P={p} sd={} steps={steps}\n   B  {COLS}", p + 6).unwrap();
            for b in bs {
                let c: Vec<&Row> = rows
                    .iter()
                    .filter(|r| r.sweep == "body" && r.p == p && r.steps == steps && r.b == b)
                    .collect();
                cell_line(&mut out, &format!("{b:>2}"), &c);
            }
        }
    }
    for b in [2, 4, 7] {
        writeln!(out, "\nprecision B={b} steps=4000\n  lambda  {COLS}").unwrap();
        for lambda in [0.25, 0.5, 1.0, 2.0, 4.0] {
            let c: Vec<&Row> = rows
                .iter()
                .filter(|r| r.sweep == "precision" && r.b == b && r.lambda == lambda)
                .collect();
            cell_line(&mut out, &format!("{lambda:>5}"), &c);
        }
    }

    // Delta on ln B for one sweep, body size and checkpoint.
    let variety = |sweep: &'static str, p: usize, steps: usize| {
        let rows = &rows;
        move |s: &[u64]| {
            let mut pts = Vec::new();
            for sd in s {
                for r in rows.iter().filter(|r| {
                    r.sweep == sweep && r.p == p && r.steps == steps && r.seed == *sd && r.delta.is_finite()
                }) {
                    pts.push(((r.b as f64).ln(), r.delta));
                }
            }
            slope(&pts)
        }
    };
    let verdict = |l: f64| if l > 0.0 { "PASS" } else { "FAIL" };

    writeln!(out, "\nvariety slope, Delta on ln B (point [95%]), overload by checkpoint").unwrap();
    for steps in [4000, 10_000, 30_000, 100_000] {
        let (p, l, h) = boot(&seeds, 0.05, &variety("overload", 2, steps));
        writeln!(out, "  steps {steps:>6}: {p:+.4} [{l:+.4}, {h:+.4}]").unwrap();
    }
    writeln!(out, "\nvariety slope (point [95%]), body by P and checkpoint").unwrap();
    for p in [8, 16] {
        for steps in [4000, 30_000] {
            let (pt, l, h) = boot(&seeds, 0.05, &variety("body", p, steps));
            writeln!(out, "  P {p:>2} steps {steps:>6}: {pt:+.4} [{l:+.4}, {h:+.4}]").unwrap();
        }
    }

    writeln!(out, "\npre-stated bar").unwrap();
    let (p, l, h) = boot(&seeds, 0.05, &variety("overload", 2, 100_000));
    let s1 = l > 0.0;
    writeln!(out, "  S1 overload slope at 100000: {p:+.4} [{l:+.4}, {h:+.4}] {}", verdict(l)).unwrap();

    let late = |s: &[u64]| {
        let mut d = Vec::new();
        for sd in s {
            for b in [8, 16, 32] {
                let get = |steps: usize| {
                    rows.iter()
                        .find(|r| r.sweep == "overload" && r.b == b && r.seed == *sd && r.steps == steps)
                        .map_or(f64::NAN, |r| r.delta)
                };
                let v = get(100_000) - get(4000);
                if v.is_finite() {
                    d.push(v);
                }
            }
        }
        d.iter().sum::<f64>() / d.len() as f64
    };
    let (p, l, h) = boot(&seeds, 0.05, &late);
    let s2 = l > 0.0;
    writeln!(out, "  S2 late reorganization, Delta(100000) - Delta(4000), B>=8: {p:+.4} [{l:+.4}, {h:+.4}] {}", verdict(l)).unwrap();

    let mut s3 = false;
    for pb in [8, 16] {
        let (p, l, h) = boot(&seeds, 0.025, &variety("body", pb, 30_000));
        s3 |= l > 0.0;
        writeln!(out, "  S3 body P={pb} slope at 30000 [97.5%]: {p:+.4} [{l:+.4}, {h:+.4}] {}", verdict(l)).unwrap();
    }

    let prec = |s: &[u64]| {
        let mut pts = Vec::new();
        for sd in s {
            for r in rows.iter().filter(|r| r.sweep == "precision" && r.seed == *sd && r.delta.is_finite()) {
                pts.push((r.lambda.log2(), r.delta));
            }
        }
        slope(&pts)
    };
    let (p, l, h) = boot(&seeds, 0.05, &prec);
    let s4 = l > 0.0;
    writeln!(out, "  S4 precision slope on log2 lambda: {p:+.4} [{l:+.4}, {h:+.4}] {}", verdict(l)).unwrap();

    let v = if s1 || s3 {
        "variety effect appears at scale"
    } else if s2 && s4 {
        "no variety effect; gap grows with training and with precision"
    } else if s2 {
        "no variety effect; gap grows with training (operating time)"
    } else if s4 {
        "no variety effect; precision widens the gap"
    } else {
        "absent at every scale reached"
    };
    writeln!(out, "\nVERDICT: {v}").unwrap();
    print!("{out}");
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    match args.get(1).map(String::as_str) {
        Some("pilot") => pilot(),
        Some("pilot2") => pilot2(),
        Some("run") => run(&args[2], first_jobs()),
        Some("scale") => run(&args[2], scale_jobs()),
        Some("summary") => summary(&args[2]),
        Some("scale-summary") => scale_summary(&args[2]),
        Some("controls") => run(&args[2], control_jobs()),
        Some("controls-summary") => controls_summary(&args[2], &args[3]),
        Some("one") => {
            let cond = match args[2].as_str() {
                "noshare" => Cond::NoShare,
                "unlimited" => Cond::Unlimited,
                _ => Cond::Main,
            };
            let job = Job::first(
                cond,
                args[3].parse().unwrap(),
                args[4].parse().unwrap(),
                args[5].parse().unwrap(),
            );
            println!("{HEADER}");
            run_job(&job).iter().for_each(|r| println!("{r}"));
        }
        _ => eprintln!("selfgap pilot | run f | summary f | pilot2 | scale f | scale-summary f | one cond b steps seed"),
    }
}
