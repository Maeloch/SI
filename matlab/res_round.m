%% Bé, M.-M., Blanchis, P., & Dulieu, C. (2004). Arrondissage des résultats de mesure Nombre de chiffres significatifs. Note technique LNHB/04-13.
function [S, V, U] = res_round(valeur, incertitude, varargin)

    switch nargin
        case 2
            facon = 2;
            elargissement = 1;
            ecrire_k = false;
            unite = '';
        case 3
            facon = varargin{1};
            elargissement = 1;
            ecrire_k = false;
            unite = '';
        case 4
            facon = varargin{1};
            elargissement = varargin{2};
            ecrire_k = false; 
            unite = '';
        case 5
            facon = varargin{1};
            elargissement = varargin{2};
            ecrire_k = varargin{3};
            unite = ''; 
        case 6
            facon = varargin{1};
            elargissement = varargin{2};
            ecrire_k = varargin{3};
            unite = varargin{4}; 
        otherwise
            error('Wrong number of inputs. Should be value, uncertainty, optional display type, optional k enlargment, optional k diplay, optional unit')
    end

    % nb_chif : nombre de decimales a conserver (note LNHB/04-13, regle x=5).
    % Peut etre negatif (arrondi a la dizaine/centaine...) pour une grosse incertitude : pas de plancher a 1.
    nb_chif = -1-floor(log10(incertitude/50));

    % N : nombre de decimales AFFICHEES (%.Nf n'accepte pas de precision negative -> on plafonne a 0 ici,
    % uniquement pour l'affichage ; nb_chif lui-meme reste negatif pour l'arrondi ci-dessous).
    N = num2str(max(nb_chif,0));

    V = round(10^nb_chif* valeur     )/10^nb_chif;

    % U : incertitude arrondie PAR EXCES (jamais au plus proche), comme
    % Application.RoundUp en VBA (source de verite reellement deployee) —
    % cf. RECONCILIATION.md §3.1. Un round() au plus proche (comme dans les
    % deux res_round.m recus) peut legerement SOUS-estimer l'incertitude
    % affichee, ce qu'on evite en metrologie.
    U_scaled = elargissement * incertitude * 10^nb_chif;
    U = ceil(U_scaled - 1e-9) / 10^nb_chif;

    % U1 : nombre de "chiffres" affiches entre parentheses en facon=1
    % (ex. "12 000 (10)"). Equivalent VBA : Application.Fixed(u*10^n, 0),
    % donc bien 10^nb_chif (peut etre negatif) — PAS 10^max(nb_chif,0),
    % qui etait la formule des deux res_round.m recus : correcte tant que
    % nb_chif >= 0, mais fausse (facteur 10^|nb_chif| en trop) des que
    % l'incertitude est assez grande pour un nb_chif negatif. Bug distinct
    % de celui du round-au-plus-proche ci-dessus, introduit quand le
    % plancher "max(nb_chif,1)" du zip a ete retire sans mettre a jour
    % cette ligne — cf. RECONCILIATION.md §3.1.
    U1 = round( U * 10^nb_chif );

	switch facon
        case 1
            formatSpec = strcat('%.',N,'f (','%d)');
            S = sprintf(formatSpec,V, U1);
            if ~strcmp(unite,'')
                S = sprintf('%s %s',S, unite);
            end
            if ecrire_k
                S = sprintf('%s (k=%1d)',S, elargissement);
            end
        case 2
            formatSpec = strcat('%.',N,'f ±',' %.',N,'f');
            S = sprintf(formatSpec,V, U);
            if ~strcmp(unite,'')
                S = sprintf('%s %s',S, unite);
            end
            if ecrire_k
                S = sprintf('%s (k=%1d)',S, elargissement);
            end
        case -1
            formatSpec = strcat('%.',N,'f');
            S = sprintf(formatSpec,V);
            if ~strcmp(unite,'')
                S = sprintf('%s %s',S, unite);
            end
        case -2
            formatSpec = strcat('%.',N,'f');
            S = sprintf(formatSpec,U);
            if ~strcmp(unite,'')
                S = sprintf('%s %s',S, unite);
            end
        otherwise
            error('Wrong display type. Should be 1: v(u); or 2: v±u; or -1: v; or -2: u');
    end
end


