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

    nb_chif = max(-1-floor(log10(incertitude/50)),1);
    
    N = num2str(nb_chif);
    V = round(round(10^nb_chif* valeur     )/10^nb_chif,nb_chif,'significant');
    U = round(elargissement*round(10^nb_chif* incertitude)/10^nb_chif,nb_chif,'significant');
    U1= round(elargissement*round(10^nb_chif* incertitude)           ,nb_chif,'significant');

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

