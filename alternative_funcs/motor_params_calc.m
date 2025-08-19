function motor_params_calc(leerlaufSpannung, leerlaufStrom, leerlaufVerlust, bremseSpannung, bremseStrom, bremseVerlust, arbeitsFreq)
leerlaufLeistung      = leerlaufSpannung * leerlaufStrom * sqrt(3);
bremseLeistung        = bremseSpannung * bremseStrom * sqrt(3);
leerlaufBlindleistung = sqrt(leerlaufLeistung ^ 2 - leerlaufVerlust ^ 2);
bremseBlindleistung   = sqrt(bremseLeistung ^ 2 - bremseVerlust ^ 2);
inductance            = bremseBlindleistung / bremseStrom ^ 2 / (4 * pi * arbeitsFreq);
mutalInductance       = leerlaufBlindleistung / (leerlaufStrom ^ 2) / (2 * pi * arbeitsFreq) - inductance;
end