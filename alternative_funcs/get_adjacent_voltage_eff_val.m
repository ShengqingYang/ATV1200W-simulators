function get_adjacent_voltage_eff_val(workspaceName, tout, startTimePoint, endTimePoint, numLevels)
enableInterPhase = false;
phaseSignature = ['A', 'B', 'C'];

timeSeqLen       = length(tout);
startTimepoint   = floor(timeSeqLen * startTimePoint);
endTimepoint     = floor(timeSeqLen * endTimePoint);

adjacentVoltR  = [];
adjacentVoltS  = [];
adjacentVoltT  = [];

adjacentVoltRS = [];
adjacentVoltST = [];
adjacentVoltTR = [];
%% Intra-phase
for numPhase = 1 : 3
  for numLevel = 1 : numLevels - 1
    adjacentVoltR0   = evalin(workspaceName, sprintf("voltage%s%d%dR", phaseSignature(numPhase), numLevel, numLevel + 1));
    adjacentVoltS0   = evalin(workspaceName, sprintf("voltage%s%d%dR", phaseSignature(numPhase), numLevel, numLevel + 1));
    adjacentVoltT0   = evalin(workspaceName, sprintf("voltage%s%d%dT", phaseSignature(numPhase), numLevel, numLevel + 1));

    adjacentVoltRS0  = evalin(workspaceName, sprintf("voltage%s%d%dRS", phaseSignature(numPhase), numLevel, numLevel + 1));
    adjacentVoltST0  = evalin(workspaceName, sprintf("voltage%s%d%dST", phaseSignature(numPhase), numLevel, numLevel + 1));
    adjacentVoltTR0  = evalin(workspaceName, sprintf("voltage%s%d%dTR", phaseSignature(numPhase), numLevel, numLevel + 1));
    %% Auto values
    adjacentVoltR    = [adjacentVoltR, eff_val_calc(adjacentVoltR0(startTimepoint : endTimepoint))]; %#ok<*AGROW> 
    adjacentVoltS    = [adjacentVoltS, eff_val_calc(adjacentVoltS0(startTimepoint : endTimepoint))];
    adjacentVoltT    = [adjacentVoltT, eff_val_calc(adjacentVoltT0(startTimepoint : endTimepoint))];
    %% Crossing values
    adjacentVoltRS   = [adjacentVoltRS, eff_val_calc(adjacentVoltRS0(startTimepoint : endTimepoint))];
    adjacentVoltST   = [adjacentVoltST, eff_val_calc(adjacentVoltST0(startTimepoint : endTimepoint))];
    adjacentVoltTR   = [adjacentVoltTR, eff_val_calc(adjacentVoltTR0(startTimepoint : endTimepoint))];
  end
end
adjacentVoltAvr      = eff_val_calc([eff_val_calc(adjacentVoltR), eff_val_calc(adjacentVoltS), eff_val_calc(adjacentVoltT)]);
adjacentVoltAvrCross = eff_val_calc([eff_val_calc(adjacentVoltRS), eff_val_calc(adjacentVoltST), eff_val_calc(adjacentVoltTR)]);

adjacentVoltMax      = max([max(adjacentVoltR), max(adjacentVoltS), max(adjacentVoltT)]);
adjacentVoltMaxCross = max([max(adjacentVoltRS), max(adjacentVoltST), max(adjacentVoltTR)]);
%% Inter-phase
if enableInterPhase == true
  voltageU3V1Data = [evalin(workspaceName, "voltageU3V1A"), evalin(workspaceName, "voltageU3V1B"), evalin(workspaceName, "voltageU3V1C")];
  voltageU1V3Data = [evalin(workspaceName, "voltageU1V3A"), evalin(workspaceName, "voltageU1V3B"), evalin(workspaceName, "voltageU1V3C")];
  voltageU3V3Data = [evalin(workspaceName, "voltageU3V3A"), evalin(workspaceName, "voltageU3V3B"), evalin(workspaceName, "voltageU3V3C")];

  voltageU3V1     = [eff_val_calc(voltageU3V1Data(startTimepoint : endTimepoint, 1)), ...
                     eff_val_calc(voltageU3V1Data(startTimepoint : endTimepoint, 2)), ...
                     eff_val_calc(voltageU3V1Data(startTimepoint : endTimepoint, 3))];
  voltageU1V3     = [eff_val_calc(voltageU1V3Data(startTimepoint : endTimepoint, 1)), ...
                     eff_val_calc(voltageU1V3Data(startTimepoint : endTimepoint, 2)), ...
                     eff_val_calc(voltageU1V3Data(startTimepoint : endTimepoint, 3))];
  voltageU3V3     = [eff_val_calc(voltageU3V3Data(startTimepoint : endTimepoint, 1)), ...
                     eff_val_calc(voltageU3V3Data(startTimepoint : endTimepoint, 2)), ...
                     eff_val_calc(voltageU3V3Data(startTimepoint : endTimepoint, 3))];
end

%%
fprintf(">> Average effective value of synonymous intra-phase voltage is %.2fV, crossing intra-phase voltage is %.2fV. \n", adjacentVoltAvr, adjacentVoltAvrCross);
fprintf(">> Maximal effective value of synonymous intra-phase voltage is %.2fV, crossing intra-phase voltage is %.2fV. \n", adjacentVoltMax, adjacentVoltMaxCross);
end
%% 
function volEffVal = eff_val_calc(voltageSeq)
volEffVal = 0;
calTimes  = 0;
for i = 1 : length(voltageSeq)
  volEffVal = volEffVal + voltageSeq(i) ^ 2;
  calTimes  = calTimes + 1;
end

volEffVal = sqrt(volEffVal / calTimes);
end
