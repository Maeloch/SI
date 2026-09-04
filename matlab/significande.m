function r = significande(valeur, incertitude, multiple_de_trois)
% SIGNIFICANDE  [mantisse, incertitude_echelle, exposant] tel que
% valeur == mantisse * 10^exposant. Avec multiple_de_trois=true, exposant
% est toujours un multiple de 3 (notation ingenieur).
%
% Absente des 4 fichiers .m recus (seulement dans le module VBA
% ChiffreSignificatif.bas) ; ajoutee ici pour la coherence avec les
% portages Python/C — cf. docs/RECONCILIATION.md.
%
% Contrairement au VBA d'origine (les deux boucles While ne terminent
% jamais pour une valeur negative), cette version opere sur abs(valeur)
% et restaure le signe : amelioration volontaire, documentee dans
% docs/RECONCILIATION.md, pas un simple portage litteral.

    if nargin < 2, incertitude = 0; end
    if nargin < 3, multiple_de_trois = false; end

    r = [0, 0, 0];
    if valeur == 0
        return
    end

    signe = sign(valeur);
    r0 = abs(valeur);
    r2 = 0;

    if ~multiple_de_trois
        while r0 >= 10
            r0 = r0 / 10;
            r2 = r2 + 1;
        end
        while r0 <= 1
            r0 = r0 * 10;
            r2 = r2 - 1;
        end
    else
        while r0 >= 1000
            r0 = r0 / 1000;
            r2 = r2 + 3;
        end
        while r0 <= 1
            r0 = r0 * 1000;
            r2 = r2 - 3;
        end
    end

    r(1) = signe * r0;
    r(2) = incertitude * 10^(-r2);
    r(3) = r2;

end
