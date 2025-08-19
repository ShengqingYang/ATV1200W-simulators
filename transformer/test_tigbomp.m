clc;
clear;
close all;
%%
primaryVoltage      = 10e3;
secondaryVoltage    = 1850;
originalOutputCurr  = 1200;
gridFreq            = 50;
imagRealRatio       = [10, 20];
equiTransImpedances = [9, 0.7];
%%
numLevels           = 9;
calibratingFactor   = 0.294;
%%
tr_impedance_gen_based_on_manufacturer_params(primaryVoltage, secondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                                   equiTransImpedances, numLevels, calibratingFactor)
%%
function tr_impedance_gen_based_on_manufacturer_params(primaryVoltage, secondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                                   equiTransImpedances, numLevels, calibratingFactor)
prototypeEquiTransShortImpedance = [3.87, 3.19, 2.87, 2.83;
                                    2.84, 2.74, 2.70, 2.80;
                                    2.85, 2.85, 3.10, 3.95];
[rolNum, colNum]                 = size(prototypeEquiTransShortImpedance);
reshapedPetsi                    = reshape(prototypeEquiTransShortImpedance', rolNum * colNum, 1);

interpolatedReshapedPetsi        = interpolator(reshapedPetsi, numLevels);
equiTransShortImpedance          = reshape(interpolatedReshapedPetsi, numLevels, 3)';

[~, cols]                  = size(equiTransShortImpedance);

minEquiImpedance           = min(min(equiTransShortImpedance));
equiTransShortImpedance    = (equiTransShortImpedance - minEquiImpedance) / (cols * calibratingFactor);
averageEquiImpedance       = max(max(equiTransShortImpedance)) / 2;

equiTransShortImpedance    = equiTransShortImpedance - averageEquiImpedance + equiTransImpedances(1) * 1e2;


impedanzStochastikProzent  = 0;

L_trans = zeros(3, 5, 4);
R_trans = zeros(3, 5, 4);

L_trans_4 = 0;
R_trans_4 = 0;
counter   = 0;

for phaseNum = 1 : 3
  for levelNum = 1 : numLevels
    equiTransImpedances(1) = equiTransShortImpedance(phaseNum, levelNum) * 1e-2;
    [l_trans, r_trans]     = transformer_params_calc(primaryVoltage, secondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                              equiTransImpedances, numLevels, impedanzStochastikProzent);
    for num = 1 : 3
      L_trans(phaseNum, levelNum, num) = l_trans(phaseNum, levelNum, num);
      R_trans(phaseNum, levelNum, num) = r_trans(phaseNum, levelNum, num);
    end
    L_trans_4 = L_trans_4 + l_trans(phaseNum, levelNum, 4);
    R_trans_4 = R_trans_4 + r_trans(phaseNum, levelNum, 4);
    counter   = counter + 1;
  end
end

for phaseNum = 1 : 3
  for levelNum = 1 : numLevels
    L_trans(phaseNum, levelNum, 4) = L_trans_4 / counter;
    R_trans(phaseNum, levelNum, 4) = R_trans_4 / counter;
  end
end
end

function interpolatedReshapedPetsi = interpolator(reshapedPetsi, numLevels)
rpLen                          = length(reshapedPetsi);
interpolationLen               = numLevels * 3;
numLevIds                      = 1 + (0 : interpolationLen - 1)/ (interpolationLen - 1) * (rpLen - 1);
interpolatedReshapedPetsi      = zeros(interpolationLen, 1);
interpolatedReshapedPetsi(1)   = reshapedPetsi(1);
interpolatedReshapedPetsi(end) = reshapedPetsi(end);
for rpId = 1 : rpLen - 1
  for numLevel = 1 : interpolationLen
    if numLevIds(numLevel) >= rpId && numLevIds(numLevel) <= rpId + 1
      slope                               = reshapedPetsi(rpId + 1) - reshapedPetsi(rpId);
      interpolatedReshapedPetsi(numLevel) = slope * (numLevIds(numLevel) - rpId) + reshapedPetsi(rpId);
    end
  end
end



end
