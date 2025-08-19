function ratedVoltage = voltage_calibration(ratedVoltage, refInputVoltPoC, ratedVoltagePoC)
ratedVoltage = ratedVoltage * ratedVoltagePoC / refInputVoltPoC;
end
