function e = exposant(valeur, multiple_de_trois)
% EXPOSANT  Raccourci vers significande(...)(3). Absente des 4 fichiers .m
% recus (seulement en VBA) ; ajoutee pour la coherence — cf.
% docs/RECONCILIATION.md.

    if nargin < 2, multiple_de_trois = false; end
    r = significande(valeur, 0, multiple_de_trois);
    e = r(3);

end
