# Biomechanics Research Project — Jump-Landing Stability Analysis

**Course:** BME 4211C – Biomechanics
**Institution:** Florida Gulf Coast University
**Semester:** Fall 2025

## Overview

This project analyzes human jump-landing biomechanics using Vicon motion capture and dual force plate data. The goal was to quantify post-landing stability by computing Center of Pressure (CoP) metrics and Time to Stabilization (TTS) across multiple jump trials.

Data was captured using a Vicon motion capture system at 200 Hz with two AMTI force plates.

## Files

| File | Description |
|------|-------------|
| `computeLandingStability.m` | Core function — computes CoP path length, SD (AP/ML), sway area, and time to stabilization |
| `landingstability.m` | Main analysis script — loops all trials, extracts force/CoP data, calls stability metrics, exports results table and plots |
| `COP_SA.m` | Standalone script — computes CoP sway area (ellipse approximation) across all trials |
| `COPswayarea.m` | Simplified sway area script using std dev of CoP in AP and ML directions |
| `Ground_Reaction_Force.m` | Extracts and sums vertical GRF (Fz) from both force plates; computes range of motion (TROM) |
| `torsoMovement.m` | Tracks and plots the vertical Y-position of the C07 (torso) marker over time |

## Metrics Computed

- **COP Path Length (COP_PL)** — total distance traveled by the center of pressure from initial contact to stabilization
- **SD_AP / SD_ML** — standard deviation of CoP in the anterior-posterior and medial-lateral directions
- **COP Sway Area (COP_SA)** — ellipse area: `π × SD_AP × SD_ML` (mm²)
- **Time to Stabilization (TTS)** — time from initial contact until the CoP velocity remains below a threshold for a sustained window

## How It Works

1. Run `autoFileLoad` (not included — provided by course) to load Vicon `.mat` exports into a `Data` struct
2. Run `landingstability.m` to process all trials, compute metrics, and export `LandingStabilityResults.xlsx`
3. Three bar chart figures are generated: COP Path Length, Sway Area, and TTS per trial

## Requirements

- MATLAB R2020a or later
- Vicon `.mat` files loaded into a `Data` struct (via `autoFileLoad`)
- Two-force-plate setup with CoP data in FP1/FP2 fields
