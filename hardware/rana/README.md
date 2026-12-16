# rana / 60 mm induction stack

This is a digital spin-test prototype, not a routed board, a complete bearing assembly or a qualified actuator. The most useful test is a paired measurement of locked-rotor torque, with and without the backing rings, at matched RMS current. Also measure breakaway and running drag with the drive off and monitor the rotor separately from both PCBs.

## Files and reproduction

- Evaluate rana.loon with vcad. The seven mechanical envelopes omit individual copper features. Dimensions are millimeters. Recheck clearances after editing geometry.
- Run `bash replay.sh` with Rust and jq. It solves the operating points from annulus-fine.json, checks energy balance and the two imposed limits at 25,500 points, and integrates spin-up at the reference point. This reuses the field solution, not its original operating-point code. Do not reuse the field tables after changing the geometry.
- The original field and optional STEP generators are preserved for provenance. The optional envelope.py OpenCascade cross-check generates rana-stack.step and checks seven solids, centroids, volumes and gaps. It requires cadquery-ocp-novtk==8.0.1.1.0 on Python 3.12.
- With Python 3, NumPy and SciPy installed, run `python compare.py --fine` to use the bundled results. To rebuild the fields run `OPENBLAS_NUM_THREADS=1 python stack.py --fine` then `OPENBLAS_NUM_THREADS=1 python annulus.py --fine`. Omit --fine throughout to regenerate the coarse case. Tested on Python 3.14 with NumPy 2.5.5 and SciPy 1.18.1. Changing the CAD does not automatically remesh these scripts: keep dimensions in motor.py, stack.py and annulus.py consistent.
- motor.py contains the original Neumann filament and PM references. stack.py computes the analytical infinite-slab comparison, circuit, and dynamics. annulus.py replaces the infinite plates with finite annuli. The JSON terms are [signed harmonic order, coupling in H per phase-current excitation, mesh resistance in Ω, modal cage inductance in H]. L is unloaded balanced series phase inductance. R at the top level is per phase per board.

## Geometry and drive

Measured from the rotor midplane, the 0.24 mm rotor ends at ±0.12 mm, each 1.16 mm stator occupies |z| = 1.12 to 2.28 mm, the adhesive extends to 2.38 mm and the ferrite ends at 3.88 mm. The nearest copper centers are at ±1.20 mm. Thus 1.20 mm is not the mechanical gap. The ring bore is 14 mm. Stators, bonds and returns are 60 mm OD; the cage carrier is 58 mm OD. No shaft, bearings, attachments, terminals, routing or encoder are included.

Model: 3 pole pairs, 9 sectors per face, 9 turns × 4 layers per coil (70 µm, 0.34 mm trace, 0.50 mm pitch), 24 cage bars at 1.60 mm × 140 µm, and 2 mm end rings centered at radii 10 and 26 mm. The stators are offset 20° mechanically with a compensating −60° electrical shift in a common view. Series phase pairs require corresponding phase permutation and polarity. A current-regulated three-phase inverter feeds the winding sets, not raw 48 V DC. The phase RMS ceiling is 0.90 × Vdc / √6. Drive voltages are sinusoidal fundamentals; switch losses, PWM ripple and current-loop tracking are not simulated.

## Predicted operating point

At 4 kHz, 5 W total stator DC copper loss, 60 °C assumed copper and 48 V DC, current is 0.470 A RMS per series phase. The air core predicts 10.67 µN·m at rest. The 1.50 mm finite rings with constant relative permeability 2200 predict 73.38 µN·m at rest and 72.67 µN·m at 1,000 rpm. Assuming 5 µN·m constant drag, laminar air shear and 5 × 10⁻⁶ kg·m² inertia gives 7.95 s to 1,000 rpm with no added load. At that speed, 5.610 W ideal input splits into 5.000 W stator copper, 0.602 W cage heat and 7.61 mW gross mechanical power. Only 6.64 mW is available for load, about 0.12% of ideal input. At 80 µN·m constant drag the nominal case does not start.

## Numerical evidence and limits

For each azimuthal order, convert the closed-loop source areas to a Hankel spectrum. Solve for the reaction potential u over a meridional half-domain with the gradient stiffness including the angular n²/r² term. In weak form the material operator applied to u equals minus the excess-permeability operator applied to the source potential. Reflect across the rotor with odd potential for reinforcing fields and even potential for opposing fields. Compute the incremental inductance matrix by reciprocity, then solve the signed-slip cage modes. Mean torque is summed over spatial harmonics and averaged over initial angle. The spin-up time integrates J dω / (T − drag − shear). No switching transient is modeled.

- Refining the grid and harmonic cutoff changed nominal starting torque from 73.25 to 73.38 µN·m. The mesh uses a 95 mm truncation boundary. The primary air-core self-term is regularized at 0.095 mm and the cage at 0.38 mm.
- At 1,000 rpm, air-core spectral and independent filament calculations agree to within 0.1%. The enlarged disk's fundamental mutual coupling agrees with the analytical infinite-slab limit within 0.01%. Electrical real power balances DC stator loss, cage heating and gross mechanical power by construction and numerical assertion. None of these checks validate hardware.
- Material is linear and lossless. Ferrite saturation, joints and discontinuities, AC copper effects, current crowding, precise via geometry, core and inverter losses, stiction, flex, runout and thermal limits remain unknown. The weak effect of plate thickness at high permeability is not a safe minimum thickness. Estimated speed is not a speed rating.

## Model references

- Muni architecture: https://muni.works/research/vision
- Induction machine physics: https://www.ocw.mit.edu/courses/6-685-electric-machines-fall-2013/0de9b020130c619030b631311d920070_MIT6_685F13_chapter8.pdf
- Initial permeability reference only, TDK N87 at 25 °C: https://www.tdk-electronics.tdk.com/download/187238/990c299b916e9f3eb7e44ad563b7f0b9/pdf-n87.pdf
- SVPWM voltage utilization: https://web.iitd.ac.in/~anandarup/nptel_high_power_conv/4_SVPWM.pdf
- Parallel disk shear: https://engineering.purdue.edu/~wassgren/teaching/ME30900/Examples/viscosity_11.pdf
