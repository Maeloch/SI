function p = prefixe(puissance)
% PREFIXE  Prefixe SI associe a l'exposant `puissance` (ex. 3 -> "k").
% Chaine vide si `puissance` n'est pas un exposant "prefixable" (ni
% multiple de 3, ni dans [-2,2]) — comportement d'origine (VBA), pas un
% bug. Absente des 4 fichiers .m recus ; ajoutee pour la coherence — cf.
% docs/RECONCILIATION.md.

    switch puissance
        case 24,  p = 'Y';
        case 21,  p = 'Z';
        case 18,  p = 'E';
        case 15,  p = 'P';
        case 12,  p = 'T';
        case 9,   p = 'G';
        case 6,   p = 'M';
        case 3,   p = 'k';
        case 2,   p = 'h';
        case 1,   p = 'da';
        case -1,  p = 'd';
        case -2,  p = 'c';
        case -3,  p = 'm';
        case -6,  p = 'µ';
        case -9,  p = 'n';
        case -12, p = 'p';
        case -15, p = 'f';
        case -18, p = 'a';
        case -21, p = 'z';
        case -24, p = 'y';
        otherwise, p = '';
    end

end
