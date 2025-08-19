function [stepTimeStart, stepTimeEnd] = set_poc_latch_signal(stepTimeStart, stepTimeEnd, location, startTimePoint, endTimePoint)

locCode       = decoder(location);
stepTimeStart(locCode(1), locCode(2)) = startTimePoint;
stepTimeEnd(locCode(1), locCode(2))   = endTimePoint;
end

function locCode = decoder(location)
location = char(location);
locCode = zeros(2, 1);
switch location(1)
  case 'A'
    locCode(1) = 1;
  case 'B'
    locCode(1) = 2;
  case 'C'
    locCode(1) = 3;
end
locCode(2) = str2num(location(2)); %#ok<ST2NM>
end