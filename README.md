# Single-Phase Grid-Connected PV Inverter: PWM, PR Current Control, LCL Filter and MPPT

MATLAB/Simulink (Simscape Electrical, Specialized Power Systems) models of a **single-phase grid-connected PV inverter**, built up in five stages. Every stage is a switched model (IGBT H-bridge at 10 kHz, 1 µs discrete step), not an averaged one.

1. **Unipolar PWM and LC filter:** an H-bridge with level-shifted carriers, feeding a standalone load.
2. **Grid-connected PR current control:** PLL synchronisation, a proportional-resonant (PR) current loop with grid-voltage feedforward, and independent P and Q steps through an L filter.
3. **LCL filter:** the same control with a passively damped LCL filter, to meet grid harmonic limits.
4. **PV array with boost converter and P&O MPPT:** the DC side on its own (two-stage approach).
5. **Single-stage PV inverter:** the PV array feeds the DC link directly. Incremental-Conductance MPPT sets the DC-link voltage, and a DC-voltage loop with power feedforward sets the grid current.

**Project page:** https://bg0710.github.io/projects/pv-inverter.html · **Technical report:** [docs/Single_Phase_PV_Inverter_Technical_Report.pdf](docs/Single_Phase_PV_Inverter_Technical_Report.pdf)

![Grid power and reactive power of the single-stage PV inverter](figures/22_stage5_pq.png)

## Key results

| Stage | Result |
|---|---|
| 1. UPWM + LC | Output voltage THD **0.49 %** (up to 25 kHz); fundamental 407.6 V, matching the LC gain 1/(1 − ω²LC) = 1.02 |
| 2. PLL + PR, L filter | P and Q steps settle in about one cycle (812 W → 1625 W, then Q = +812 var); grid-current THD **5.28 %**, with the 10 kHz component at 4.8 % (not grid-compliant) |
| 3. LCL filter | Grid-current THD **1.28 %** with the same control; 10 kHz component about 6× lower |
| 4. PV + boost + P&O | P<sub>pv</sub> ≈ 430 W / ≈ 850 W at 500 / 1000 W/m² against P<sub>mpp</sub> ≈ 430 / 853 W; converter efficiency ≈ 99 % |
| 5. Single-stage PV + IncCond | **2.97 kW / 1.50 kW** to the grid at 1000 / 500 W/m² (≈ 99.5 % of P<sub>mpp</sub>), unity power factor, grid-current THD **1.44 % / 2.06 %** |

## Repository structure

```text
Single-Phase-PV-Grid-Inverter/
├── models/
│   ├── stage1_upwm_lc.slx                 H-bridge, unipolar PWM, LC filter, switched load
│   ├── stage2_pll_pr_L_filter.slx         grid-connected, PLL + PR current control, L filter
│   ├── stage3_lcl_filter.slx              same control with a damped LCL filter
│   ├── stage4_pv_boost_po_mppt.slx        PV array, boost converter, P&O MPPT, resistive load
│   └── stage5_single_stage_pv_grid.slx    PV array on the DC link, IncCond MPPT, DC-voltage loop, LCL, grid
├── matlab/
│   └── IncCond_MPPT.m                     the Incremental-Conductance MATLAB Function used in Stage 5
├── figures/                               Simulink diagrams and results for every stage (01–30)
└── docs/
    ├── Single_Phase_PV_Inverter_Technical_Report.pdf
    └── report_source/                     LaTeX source of the report
```

## How to run

1. Open MATLAB **R2024b** or newer with Simulink and Simscape Electrical.
2. Open any model in `models/` and press **Run**. All parameters are set inside the blocks; no workspace variables are needed.
3. Total harmonic distortion was measured with the powergui **FFT Analyzer** on the logged scope data: 5 cycles, fundamental 50 Hz, maximum frequency 25 kHz, and *Max THD frequency* set to the maximum frequency. Start times: 0.3 s (Stages 1–3), 0.8 s and 1.8 s (Stage 5).

Stop times: 0.5 s (Stage 1), 0.6 s (Stages 2–3), 1 s (Stage 4), 2 s (Stage 5). Stage 5 takes a few minutes because of the 1 µs step over 2 s.

## Common parameters (Stages 1–3, 5)

| Parameter | Value |
|---|---:|
| DC link | 400 V (ideal source in Stages 1–3; PV array at its MPP ≈ 406 V in Stage 5) |
| Grid | 230 V RMS (325 V peak), 50 Hz |
| Switching | unipolar PWM, two level-shifted 10 kHz carriers |
| Solver | powergui discrete, 1 µs |
| Modulation | m = (PR output + v<sub>g</sub>) / 400, limited to ±1 |

## Stage details

### Stage 1: Unipolar PWM with an LC filter
- Leg A switches against the positive carrier and leg B against the negative carrier, so the bridge output has three levels (+V<sub>dc</sub>, 0, −V<sub>dc</sub>), and its ripple sits at the carrier frequency.
- L = 2 mH, C = 100 µF, 50 Ω load, with a second 50 Ω connected from 0.12 s to 0.24 s. The load current goes 8 → 16 → 8 A.
- Filter resonance f<sub>r</sub> = 1/(2π√(LC)) ≈ 356 Hz. The small low-order harmonics near 150–450 Hz are boosted by this lightly damped resonance (Q ≈ 11).

### Stage 2: PLL + PR current control (L filter, 6 mH)
- Reference i* = I<sub>a</sub> sin θ + I<sub>r</sub> cos θ, with θ from the PLL. The sin θ part is active current and the cos θ part is reactive current.
- PR controller G(s) = k<sub>p</sub> + k<sub>r</sub> s/(s² + ω<sub>0</sub>²), k<sub>p</sub> = 15, k<sub>r</sub> = 1000, ω<sub>0</sub> = 2π·50. Grid-voltage feedforward removes the start-up current spike: without it the first cycle reached −87 A.
- Test: I<sub>a</sub> 5 → 10 A at 0.2 s, then I<sub>r</sub> 0 → 5 A (injecting) at 0.4 s.
- Result: P = 812 W → 1625 W, then Q = +812 var at PF ≈ 0.89. The Q step briefly pulls P down to about 1440 W (cross-coupling through the PLL and the ideal resonator).

### Stage 3: LCL filter
- L<sub>1</sub> = 3 mH, C = 10 µF with R<sub>d</sub> = 5 Ω in series, L<sub>2</sub> = 1 mH. Resonance ≈ 1.84 kHz, inside the usual window 10·f<sub>g</sub> < f<sub>res</sub> < f<sub>sw</sub>/2.
- The grid-side current is controlled. k<sub>p</sub> is reduced to 6 so the loop bandwidth stays below the resonance.
- Passive-damping trade-off:

| | R<sub>d</sub> = 3 Ω, k<sub>p</sub> = 10 | R<sub>d</sub> = 5 Ω, k<sub>p</sub> = 6 (final) |
|---|---|---|
| Resonance cluster (~1.8 kHz) | 0.48 % | 0.22 % |
| 10 kHz component | 0.54 % | 0.83 % |
| THD | 1.34 % | **1.28 %** |

### Stage 4: PV array, boost converter and P&O MPPT
- PV array: 2 series × 2 parallel modules (213 W, V<sub>mp</sub> = 29 V, I<sub>mp</sub> = 7.35 A), 25 °C. Irradiance 500 → 1000 W/m² at 0.5 s.
- Boost: L = 2 mH, C<sub>in</sub> = 470 µF, C<sub>out</sub> = 2 mF, 50 Ω load, 10 kHz.
- P&O runs every **5 ms** (Unit Delay blocks), with a duty step of 0.01, starting from D = 0.6, and limited to [0, 0.8] inside the accumulator loop.
- Result: duty 0.60 → 0.72, V<sub>out</sub> 146 → 205 V, P<sub>pv</sub> within about 1 % of the P–V curve peak at both irradiance levels.
- The first version lost about 250 W of 600 W. The causes were a 50 µs solver step (only 2 samples per PWM period), a 0.2 mH / 1 Ω inductor, `Memory` blocks that delayed by one solver step instead of one MPPT sample, and a 0.1 ms MPPT period.

### Stage 5: Single-stage PV inverter
- PV array: 14 series modules, so V<sub>mpp</sub> ≈ 406 V (matching the 400 V DC link of Stages 1–3) and P<sub>mpp</sub> ≈ 2.98 kW. DC link 3000 µF, charged to 406 V at t = 0.
- IncCond MPPT (`matlab/IncCond_MPPT.m`) runs every **20 ms** with a 1 V step and V<sub>ref</sub> ∈ [360, 460] V. Its inputs pass through 10 ms low-pass filters to reject the 100 Hz DC-link ripple.
- DC-voltage loop: PI(V<sub>dc</sub> − V<sub>ref</sub>), K<sub>p</sub> = 0.2, K<sub>i</sub> = 1, output limited to ±10 A with clamping anti-windup. It is added to the power feedforward I<sub>ff</sub> = 2P<sub>pv</sub>/V̂<sub>g</sub>. The current reference is I<sub>pk</sub> sin θ (unity power factor), and the PR controller and LCL filter are the same as in Stage 3.
- Test: irradiance 1000 → 500 W/m² at 1.0 s.

| | 1000 W/m² | 500 W/m² |
|---|---|---|
| V<sub>ref</sub> (IncCond) | 406–407 V | 409–410 V |
| P<sub>grid</sub> | ≈ 2.97 kW | ≈ 1.50 kW |
| DC-link ripple (100 Hz) | ≈ ±4 V | ≈ ±2 V |
| Grid-current THD | 1.44 % | 2.06 % |
| 3rd harmonic / 10 kHz component | 1.23 % / 0.47 % | 1.32 % / 0.95 % |

- **The 3rd harmonic** comes from the 100 Hz DC-link ripple of single-phase power flow: a little of it passes through the DC-voltage loop into the current amplitude.
- **The 10 kHz component** is about the same in amperes at both irradiance levels, so as a percentage it doubles at half the current.
- Debugging notes:
  - The first version limited the PI output to [0, 25] A, so it could not reduce the current. V<sub>dc</sub> floated and the MPPT ran to its 460 V limit (`figures/27`). Allowing a ±10 A correction with anti-windup fixed it.
  - With K<sub>p</sub> = 0.1, the loop crossover (≈ 13 rad/s) sat on the PI zero (10 rad/s). The result was a slow, poorly damped oscillation. K<sub>p</sub> = 0.2 gives about 60° phase margin.

## Limitations and next steps
- A 100 Hz notch filter in the DC-voltage feedback, to remove the 3rd-harmonic coupling.
- Active damping of the LCL resonance (capacitor-current feedback) in place of the 5 Ω resistor.
- Weak-grid operation (grid impedance) and PLL robustness.
- P&O vs IncCond under fast irradiance ramps and partial shading.

## Author

**Bhargab Gogoi** · M.Tech (Smart Electric Grid), NIT Warangal · gogoibhargab77@gmail.com
