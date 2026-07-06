%% playback_calibration.m
%
% Purpose:
%   Designs an FIR compensation (inverse) filter that corrects a speaker's
%   playback response so that the emitted sound matches a target/reference
%   noise spectrum. Used to calibrate the acoustic stimulus prior to
%   anthropogenic-noise exposure trials on marine deuterostome invertebrates.
%
% Workflow:
%   1. Load the recorded speaker output ("signal.wav") and the reference/
%      target signal ("reg.wav").
%   2. Estimate the power spectral density (PSD) of both signals via Welch's
%      method.
%   3. Compute the frequency-domain compensation function H(f) = sqrt(PSD_out
%      / PSD_in), i.e. the correction needed to flatten the speaker's
%      response relative to the target.
%   4. Restrict correction to the frequency band of interest (f_lo to f_hi),
%      zeroing the filter response outside this band to avoid amplifying
%      noise/artifacts at frequencies not relevant to the experiment.
%   5. Design an FIR filter (fir2) that approximates this compensation curve.
%   6. Save the filter coefficients (FilterCoefs.mat) for reuse.
%   7. Apply the filter to the original output signal, normalize amplitude,
%      and write the corrected playback file ("new_playback.wav") to be
%      used as the calibrated stimulus in playback trials.
%
% Inputs (expected in working directory):
%   signal.wav   - recorded output of the playback speaker
%   reg.wav      - reference/target signal the speaker should reproduce
%
% Outputs:
%   FilterCoefs.mat   - FIR filter coefficients (B, A) for the compensation filter
%   new_playback.wav  - compensated playback signal, ready for use in trials
%
% Parameters:
%   fftLength = 4096   - FFT/window length used for PSD estimation and filter design
%   f_lo, f_hi         - frequency band (Hz) over which compensation is applied
%
% Requires: MATLAB Signal Processing Toolbox (pwelch, fir2)

%% Load audio signals
[out, Fs] = audioread('signal.wav');   % recorded speaker output
[in, Fs]  = audioread('reg.wav');      % reference/target signal

dt = 1/Fs;
t_out = (0:dt:(length(out)-1)*dt);
t_in  = (0:dt:(length(in)-1)*dt);

%% Estimate power spectral densities (Welch's method)
fftLength = 4096;
[PSDout, Freq] = pwelch(out, ones(fftLength,1), [], fftLength, Fs);
[PSDin,  Freq] = pwelch(in,  ones(fftLength,1), [], fftLength, Fs);

%% Compute frequency-domain compensation function
Hcmp = sqrt(PSDout ./ PSDin);

% Restrict compensation to the frequency band of interest
f_lo = 10;     % Hz
f_hi = 10000;  % Hz
lo = round(f_lo / (Fs/fftLength)) + 1;
hi = round(f_hi / (Fs/fftLength)) + 1;
Hcmp(1:lo) = 0;
Hcmp(hi:length(Hcmp)) = 0;

%% Design FIR compensation filter
wn = Freq / max(Freq);           % normalize frequency axis to [0,1]
B = fir2(fftLength, wn, Hcmp);   % FIR filter coefficients
A = 1;                           % FIR filter -> denominator is 1

% Save filter coefficients for reuse in future playback sessions
save FilterCoefs.mat B A

%% Apply compensation filter to the speaker output signal
outcmp = filter(B, A, out);
outcmp = outcmp * 0.9 / max(abs(outcmp));   % normalize to avoid clipping

%% Write calibrated playback file
filename = 'new_playback.wav';
audiowrite(filename, outcmp, Fs);
