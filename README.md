# BME Biomechanics Research

MATLAB scripts from **BME 4211C – Biomechanics** at Florida Gulf Coast University (Fall 2025). This repo contains an original research project analyzing human jump-landing stability using Vicon motion capture and dual force plate data, alongside signal processing and EMG lab work.

**Author:** Saun-Jay Samuels
**Program:** Biomedical Engineering, FGCU

---

## Repository Structure

```
BME-Biomechanics-Research/
├── research-project/
│   ├── computeLandingStability.m    ← Core stability function (COP metrics + TTS)
│   ├── landingstability.m           ← Main analysis pipeline (all trials)
│   ├── COP_SA.m                     ← CoP sway area across trials
│   ├── COPswayarea.m                ← Simplified sway area calculation
│   ├── Ground_Reaction_Force.m      ← Vertical GRF extraction & TROM
│   ├── torsoMovement.m              ← Torso marker trajectory plot
│   └── README.md
│
└── lab-work/
    ├── Q1_SineWave.m                ← Signal generation
    ├── Q2_Low_pass_filter.m         ← Butterworth low-pass filtering
    ├── EMGopt.m                     ← EMG bandpass, rectify, envelope, correlation
    └── README.md
```

---

## Research Project — Jump-Landing Stability Analysis

The research project quantifies post-landing stability in human subjects performing jump trials. Using dual force plates and Vicon motion capture (200 Hz), the scripts compute:

- **CoP Path Length** — total center of pressure displacement from landing to stabilization
- **CoP Sway Area** — ellipse approximation: `π × SD_AP × SD_ML`
- **Time to Stabilization (TTS)** — time from initial ground contact until CoP velocity falls and stays below a threshold
- **Ground Reaction Forces** — summed vertical Fz from two force plates
- **Torso Movement** — Y-axis displacement of the C07 thoracic marker

Results are exported to `LandingStabilityResults.xlsx` with bar chart visualizations per trial.

---

## Lab Work — Signals & EMG Processing

Covers core DSP concepts applied to biomedical signals:

- Sine wave generation and visualization
- Digital low-pass Butterworth filtering with `filtfilt` (zero-phase)
- Full EMG pipeline: bandpass → rectification → low-pass envelope → force correlation

---

## Requirements

- MATLAB R2020a or later
- Signal Processing Toolbox
- Vicon-exported `.mat` files (loaded via `autoFileLoad` — course-provided)
