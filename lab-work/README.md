# BME 4211C Lab Work — Signals & EMG Processing

**Course:** BME 4211C – Biomechanics
**Institution:** Florida Gulf Coast University
**Semester:** Fall 2025

## Overview

MATLAB scripts developed during lab exercises covering signal generation, digital filtering, and EMG signal processing.

## Files

| File | Description |
|------|-------------|
| `Q1_SineWave.m` | Generates and plots a sine wave with defined amplitude and frequency |
| `Q2_Low_pass_filter.m` | Loads a signal from file, applies a low-pass Butterworth filter, and plots before/after |
| `EMGopt.m` | Full EMG processing pipeline — bandpass filter, rectification, low-pass envelope, and correlation with force data |

---

## `Q1_SineWave.m`
Constructs a sine wave (`A = 3.5 V`, `f = 1.6 Hz`) over a time vector and plots it. Demonstrates basic signal generation and plotting in MATLAB.

---

## `Q2_Low_pass_filter.m`
Loads a `Signal.mat` file, extracts the time and signal columns, computes the sampling frequency, designs a low-pass Butterworth filter, applies it with `filtfilt`, and overlays the raw vs. filtered signal on a single plot.

**Key parameters:**
- Filter type: Butterworth low-pass
- `filtfilt` used for zero-phase distortion

---

## `EMGopt.m`
Optimized EMG processing pipeline for correlation analysis between muscle activation and force output.

**Pipeline stages:**
1. Load `muscle.mat` and extract time, EMG, and force columns
2. Zero-offset the signals
3. Bandpass filter (20–450 Hz) to isolate the EMG frequency band
4. Full-wave rectification
5. Low-pass envelope extraction
6. Cross-correlation between EMG envelope and force signal
7. Plot all stages with time-aligned subplots

## Requirements

- MATLAB R2019b or later
- Signal Processing Toolbox (`butter`, `filtfilt`, `bandpass`)
- `Signal.mat` (for Q2), `muscle.mat` (for EMGopt) — lab-provided data files
