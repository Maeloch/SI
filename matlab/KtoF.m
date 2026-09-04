function res = KtoF(val)
% KtoF — Kelvin vers Fahrenheit. Absente des fichiers .m reçus (seules 5
% des 6 conversions existaient côté Matlab isolé) alors que les 6 sont
% présentes en VBA (SystemeUnites.bas) — cf. docs/RECONCILIATION.md §3.6.
% Ajoutée ici par composition, à l'identique de la fonction VBA KtoF
% (KtoF = CtoF(KtoC(x))).

    res = CtoF(KtoC(val));

end
