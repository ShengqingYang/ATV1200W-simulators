function [powerFactor, newVoltWave, newCurrWave] = get_power_factor(voltageWave, currentWave, timeSeq)
%GET_POWER_FACTOR Summary of this function goes here
%   Detailed explanation goes here

centralFreq                       = 50;
bandwidth                         = 5;


[freqSeq, fftVoltage, fftCurrent] = fourier_spectrum(voltageWave, currentWave, timeSeq);
[newVoltWave, newCurrWave]        = get_filtered_wave(freqSeq, fftVoltage, fftCurrent, centralFreq, bandwidth);



powerFactor                       = power_factor_calc(newVoltWave, newCurrWave);


end

function [freqSeq, fftVoltage, fftCurrent] = fourier_spectrum(voltage, current, tout)
timeLen                = length(tout);
T_start                = tout(1);
T_end                  = tout(end);
freqSeq                = (- timeLen / 2 + 1 : timeLen / 2) / (T_end - T_start);
freqShift              = (freqSeq(1) + freqSeq(end));
if mod(length(freqSeq), 2) == 1
  freqShift            = freqShift / 2;
end
freqSeq                = ifftshift(freqSeq - freqShift);

if ~iscolumn(freqSeq)
  freqSeq              = freqSeq';
end

fftVoltage             = fft(voltage);
fftCurrent             = fft(current);

if ~iscolumn(fftVoltage)
  fftVoltage            = fftVoltage';
end

if ~iscolumn(fftCurrent)
  fftCurrent            = fftCurrent';
end

end

function [newVoltWave, newCurrWave] = get_filtered_wave(freqSeq, fftVoltage, fftCurrent, centralFreq, bandwidth)
freqLen    = length(freqSeq);
fftSeqVolt = zeros(size(fftVoltage));
fftSeqCurr = zeros(size(fftCurrent));

for freqPnt = 1 : freqLen
  if abs(freqSeq(freqPnt)) < centralFreq + bandwidth && abs(freqSeq(freqPnt)) > centralFreq - bandwidth
    fftSeqVolt(freqPnt) = fftVoltage(freqPnt);
    fftSeqCurr(freqPnt) = fftCurrent(freqPnt);
  end
end
newVoltWave = ifft(fftSeqVolt);
newCurrWave = ifft(fftSeqCurr);
end

function powerFactor = power_factor_calc(voltageWave, currentWave)

waveformLen = length(voltageWave);

calcTimes   = 0;
effValVolt  = 0;
effValCurr  = 0;

for i = 1 : waveformLen
  effValCurr = effValCurr + currentWave(i) ^ 2;
  effValVolt = effValVolt + voltageWave(i) ^ 2;
  calcTimes  = calcTimes + 1;
end

effValVolt    = sqrt(effValVolt / calcTimes);
effValCurr    = sqrt(effValCurr / calcTimes);

apparentPower = effValVolt * effValCurr;

activePower   = 0;
for i = 1 : waveformLen
  activePower = activePower + currentWave(i) * voltageWave(i);
end

powerFactor   = activePower / apparentPower / calcTimes;

end