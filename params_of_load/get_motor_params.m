function [statorWiderstand, statorInductance, equiRotorWiderstand, rotorInductance, magneticResistance, magneticInductance] = get_motor_params(ratedVoltage, ratedCurrent, freq, ratedDrehzahl, rotorVoltage, overloadFactor, efficiency, powerFactor, poleNum)

ratedPhaseVoltage       = ratedVoltage / sqrt(3);
ratedPower              = ratedVoltage * ratedCurrent * sqrt(3) * powerFactor * efficiency;
beta                    = acos(powerFactor);           % 电机额定功率因数角
synchronDrehzahl        = 60 * freq / poleNum * 2;
ratedSlipRate           = (synchronDrehzahl - ratedDrehzahl) / synchronDrehzahl;
% rsrThreshold            = 1e-9;
% if ratedSlipRate <= rsrThreshold
%   ratedSlipRate         = rsrThreshold;
% end
criticalSlipRate        = overloadFactor * ratedSlipRate * (2 / (1 - 2 * ratedSlipRate * (overloadFactor - 1)) - 1 / (2 * (overloadFactor ^ 2))); %临界转差率
ratedRotorPowerFactor   = ratedSlipRate * (1 - ratedSlipRate) / criticalSlipRate;   %额定转子电流的功率因数角
statorRotorVoltageRatio = ratedVoltage / (rotorVoltage * (1 + ratedSlipRate) * (sqrt(1 + ratedRotorPowerFactor ^ 2))); %定转子电压变比
modifierCoeff           = ratedVoltage / (statorRotorVoltageRatio * rotorVoltage); %修正系数
ratedShortImagImpedance = 3 * ratedPhaseVoltage ^ 2 * efficiency / (ratedPower * (ratedRotorPowerFactor + 1 / ratedRotorPowerFactor)); %额定短路漏电抗
statorWiderstand        = (sqrt(3 * ratedPhaseVoltage ^ 2 * (1 - ratedSlipRate) / (1.015 * ratedPower * overloadFactor * ratedShortImagImpedance) - 1) - 1) * ratedShortImagImpedance / modifierCoeff;%定子电阻R1
equiRotorWiderstand     = 3 * ratedPhaseVoltage ^ 2 * efficiency * ratedSlipRate / (modifierCoeff ^ 2 * ratedPower * (ratedRotorPowerFactor ^ 2 + 1));%折算到定子侧的转子电阻
unityIdealNullLoadCurr  = (sin(beta) - cos(beta) * ratedRotorPowerFactor);   %理想空载电流的标幺值
statorRotorResQuotient  = statorWiderstand / equiRotorWiderstand;
magneticResistance      = ratedPower / (3 * (unityIdealNullLoadCurr ^ 2) * (ratedCurrent ^ 2)) * (1 / efficiency - 1 - 1.015 * ratedSlipRate / (1 - ratedSlipRate) * (1 + statorRotorResQuotient) - 0.015) - statorWiderstand;%激磁电阻
zwischenVariable        = (1 / unityIdealNullLoadCurr - sin(beta)) / (cos(beta) - statorWiderstand * ratedCurrent / ratedPhaseVoltage);
magneticImagImpedance   = sqrt((ratedPhaseVoltage * cos(beta) / ratedCurrent - statorWiderstand) * (1 + zwischenVariable ^ 2) * equiRotorWiderstand / ratedSlipRate);%激磁电抗
statorImagImpedance     = ratedPhaseVoltage * (zwischenVariable * cos(beta) + sin(beta)) / ratedCurrent - zwischenVariable * statorWiderstand - magneticImagImpedance;%定子漏抗
rotorImagImpedance      = equiRotorWiderstand * zwischenVariable / ratedSlipRate - magneticImagImpedance;%折算到定子侧的转子漏抗
magneticInductance      = magneticImagImpedance / (2 * pi * freq);
statorInductance        = statorImagImpedance / (2 * pi * freq);
rotorInductance         = rotorImagImpedance / (2 * pi * freq);
end