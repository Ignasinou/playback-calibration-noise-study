# Playback Calibration for Anthropogenic Noise Exposure Trials

MATLAB script used to calibrate speaker playback for controlled anthropogenic-noise
exposure experiments, as described in:

> **Experimental design for testing the impact of anthropogenic noise on marine
> deuterostome invertebrates in laboratory**

## What it does

`playback_calibration.m` designs an FIR inverse (compensation) filter that
corrects for the frequency response of the playback speaker used in the
exposure tank, so that the sound actually emitted matches the intended target
noise spectrum as closely as possible over the experimental frequency band
(10 Hz – 10 kHz by default).

The workflow:

1. Record the speaker's raw output (`signal.wav`) and load the intended
   reference/target signal (`reg.wav`).
2. Estimate the power spectral density of both signals (Welch's method).
3. Compute the compensation curve `H(f) = sqrt(PSD_out / PSD_in)`.
4. Restrict the correction to the frequency band of interest.
5. Fit an FIR filter (`fir2`) to this compensation curve.
6. Apply the filter to the original signal and export a corrected playback
   file (`new_playback.wav`) for use as the calibrated experimental stimulus.

## Requirements

- MATLAB
- Signal Processing Toolbox (`pwelch`, `fir2`)

## Usage

Place `signal.wav` (recorded speaker output) and `reg.wav` (reference signal)
in the working directory, then run:

```matlab
playback_calibration
```

This produces:
- `FilterCoefs.mat` — FIR filter coefficients (`B`, `A`)
- `new_playback.wav` — calibrated playback signal

