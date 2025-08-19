function structParamsAccompany = gather_accompany_from_workspace(workspaceName, numLevels, transformerCalcM)
%GATHER_ACCOMPANY_FROM_WORKSPACE Summary of this function goes here
%   Detailed explanation goes here
structParamsAccompany = struct();
structTotalHarmonic   = struct();
% dataNames = {};

structsInverter = [];
structsRectifer = [];
structsCapacitor = [];
structsTransformer = [];

phaseSignatures       = ["A", "B", "C"];
transformerSignatures = ["U", "V", "W"];

% accompany gathering

structInverterAccompany    = struct();
structRectifierAccompany   = struct();
structCapacitorAccompany   = struct();
structTransformerAccompany = struct();

for accompany = 1 : 2
  
  for numPhase = 1 : 3
    structInverter    = struct();
    structRectifier   = struct();
    structCapacitor   = struct();
    structTransformer = struct();
    for numLevel = 1 : numLevels
      for numIgbt = 1 : 4
        currKeyName  = sprintf("I_%d%d", numLevel, numIgbt);
        currVarName  = sprintf("I_IGBT_%d_%d%d_%s", accompany, numLevel, numIgbt, phaseSignatures(numPhase));
        currVariable = evalin(workspaceName, currVarName);
        structInverter.(currKeyName) = currVariable;
        clearExpression = sprintf('clear("%s")', currVarName);
        evalin('base', clearExpression);

        voltKeyName  = sprintf("V_%d%d", numLevel, numIgbt);
        voltVarName  = sprintf("V_IGBT_%d_%d%d_%s", accompany, numLevel, numIgbt, phaseSignatures(numPhase));
        voltVariable = evalin(workspaceName, voltVarName);
        structInverter.(voltKeyName) = voltVariable;
        clearExpression = sprintf('clear("%s")', voltVarName);
        evalin('base', clearExpression);
      end

      for numFwd = 1 : 4
        currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numFwd);
        currVarName  = sprintf("I_DIODE_%d_%d%d_%s", accompany, numLevel, numFwd, phaseSignatures(numPhase));
        currVariable = evalin(workspaceName, currVarName);
        structInverter.(currKeyName) = currVariable;
        clearExpression = sprintf('clear("%s")', currVarName);
        evalin('base', clearExpression);

        voltKeyName  = sprintf("V_DIODE_%d%d", numLevel, numFwd);
        voltVarName  = sprintf("V_DIODE_%d_%d%d_%s", accompany, numLevel, numFwd, phaseSignatures(numPhase));
        voltVariable = evalin(workspaceName, voltVarName);
        structInverter.(voltKeyName) = voltVariable;
        clearExpression = sprintf('clear("%s")', voltVarName);
        evalin('base', clearExpression);
      end

      for numRect = 1 : 6
        currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numRect);
        currVarName  = sprintf("RECT_%d_%d%d_%s", accompany, numLevel, numRect, phaseSignatures(numPhase));
        currVariable = evalin(workspaceName, currVarName);
        structRectifier.(currKeyName) = currVariable;
        clearExpression = sprintf('clear("%s")', currVarName);
        evalin('base', clearExpression);

        voltKeyName  = sprintf("V_DIODE_%d%d", numLevel, numRect);
        voltVarName  = sprintf("V_RECT_%d_%d%d_%s", accompany, numLevel, numRect, phaseSignatures(numPhase));
        voltVariable = evalin(workspaceName, voltVarName);
        structRectifier.(voltKeyName) = voltVariable;
        clearExpression = sprintf('clear("%s")', voltVarName);
        evalin('base', clearExpression);
      end

        
      currKeyName  = sprintf("capCurr%d", numLevel);
      % currVarName  = sprintf("transformerCurrent%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
      currVarName  = sprintf("CAP_CURR_%d_%d_%s", accompany, numLevel, phaseSignatures(numPhase));
      currVariable = evalin(workspaceName, currVarName);
      structCapacitor.(currKeyName) = currVariable;
      clearExpression = sprintf('clear("%s")', currVarName);
      evalin('base', clearExpression);

      voltKeyName  = sprintf("capVolt%d", numLevel);
      voltVarName  = sprintf("CAP_VOLT_%d_%d_%s", accompany, numLevel, phaseSignatures(numPhase));
      voltVariable = evalin(workspaceName, voltVarName);
      structCapacitor.(voltKeyName) = voltVariable;
      clearExpression = sprintf('clear("%s")', voltVarName);
      evalin('base', clearExpression);


      for numTrans = 1 : 3
        currKeyName  = sprintf("transCurr%d%s", numLevel, transformerSignatures(numTrans));
        if transformerCalcM == 1
          currVarName  = sprintf("transformerCurrent%d%s%d%s", accompany, phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
        else
          currVarName  = sprintf("transformerPhCurrent%d%s%d%s", accompany, phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
        end
        currVariable = evalin(workspaceName, currVarName);
        structTransformer.(currKeyName) = currVariable;
        clearExpression = sprintf('clear("%s")', currVarName);
        evalin('base', clearExpression);

        voltKeyName  = sprintf("transVolt%d%s", numLevel, transformerSignatures(numTrans));
        voltVarName  = sprintf("transformerVoltage%d%s%d%s", accompany, phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
        % voltVarName  = sprintf("transformerVoltage%d%d%s", numPhase, numLevel, phaseSignatures(numPhase));
        voltVariable = evalin(workspaceName, voltVarName);
        structTransformer.(voltKeyName) = voltVariable;
        clearExpression = sprintf('clear("%s")', voltVarName);
        evalin('base', clearExpression);
      end
    end
    structsInverter    = [structsInverter, structInverter];       %#ok<AGROW> 
    % structRectifier
    structsRectifer    = [structsRectifer, structRectifier];      %#ok<AGROW> 
    % structTransformer
    structsCapacitor   = [structsCapacitor, structCapacitor];     %#ok<AGROW> 
    structsTransformer = [structsTransformer, structTransformer]; %#ok<AGROW> 
  end
  structInverterAccompanyKey    = sprintf("accompany%d", accompany);
  structInverterAccompany.(structInverterAccompanyKey)       = structsInverter;
  structRectifierAccompanyKey   = sprintf("accompany%d", accompany);
  structRectifierAccompany.(structRectifierAccompanyKey)     = structsRectifer;
  structCapacitorAccompanyKey   = sprintf("accompany%d", accompany);
  structCapacitorAccompany.(structCapacitorAccompanyKey)     = structsCapacitor;
  structTransformerAccompanyKey = sprintf("accompany%d", accompany);
  structTransformerAccompany.(structTransformerAccompanyKey) = structsTransformer;
  
  voltKeyName  = sprintf("outputVolt%d%s", accompany, transformerSignatures(numPhase));
  voltVarName  = sprintf("outputVoltage%d%s", accompany, transformerSignatures(numPhase));
  voltVariable = evalin(workspaceName, voltVarName);
  structTotalHarmonic.(voltKeyName) = voltVariable;
  clearExpression = sprintf('clear("%s")', voltVarName);
  evalin('base', clearExpression);
end

% for numPhase

structTotalTransformer = struct();
for accompany = 0 : 2
  for numTransMain = 1 : 3
    currKeyName  = sprintf("transCurrMain%d%s", accompany, transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentMain%d%s", accompany, transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltMain%d%s", accompany, transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageMain%d%s", accompany, transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("transCurrOut%d%s", accompany, transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentOut%d%s", accompany, transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltOut%d%s", accompany, transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageOut%d%s", accompany, transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);
  end
  
end


for accompany = 0 : 2
  for numHarmonicNum = 1 : 3

    currKeyName  = sprintf("inputCurr%d%s", accompany, transformerSignatures(numHarmonicNum));
    currVarName  = sprintf("inputCurrent%d%s", accompany, transformerSignatures(numHarmonicNum));
    currVariable = evalin(workspaceName, currVarName);
    structTotalHarmonic.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    

    currKeyName  = sprintf("outputCurr%d%s", accompany, transformerSignatures(numHarmonicNum));
    currVarName  = sprintf("outputCurrent%d%s", accompany, transformerSignatures(numHarmonicNum));
    currVariable = evalin(workspaceName, currVarName);
    structTotalHarmonic.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

  end
end

structParamsAccompany.("structsInverter")        = structInverterAccompany;
structParamsAccompany.("structsRectifer")        = structRectifierAccompany;
structParamsAccompany.("structsCapacitor")       = structCapacitorAccompany;
structParamsAccompany.("structsTransformer")     = structTransformerAccompany;
structParamsAccompany.("structTotalTransformer") = structTotalTransformer;
structParamsAccompany.("structTotalHarmonic")    = structTotalHarmonic;
end

