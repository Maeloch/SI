function val = unit(unit_name)

%% Mise en cache et vérification pour accélerer le processus
persistent cache

if isempty(cache)
    cache = containers.Map('KeyType','char','ValueType','double');
end

if cache.isKey(unit_name)
    val = cache(unit_name);
    return
end

%% Unités fondamentales

% La fonction prefix trouve le préfixe le cas échéant et en profite pour
% chercher l'unité qui correspond. Le nom est assez mal choisi... On gagne
% du temps de calcul en muxant les deux fonctions.

[unit_names,matches] = strsplit(unit_name,{'/','.','*'});
% disp(unit_names);
% disp(matches);


unit_name = unit_names{1};
if str2double(unit_name(end)) >=2 && str2double(unit_name(end)) <=9
    val = prefix(unit_name(1:end-1))^str2double(unit_name(end));
else
    val = prefix(unit_name);
end


for i=2:length(unit_names)
    
    unit_name = unit_names{i};

    if strcmp(unit_name(end),'2') || strcmp(unit_name(end),'3') || strcmp(unit_name(end),'4') || strcmp(unit_name(end),'5')
        
        if strcmp(matches{i-1},'/')
            val = val / prefix(unit_name(1:end-1))^str2double(unit_name(end));
        else
            val = val * prefix(unit_name(1:end-1))^str2double(unit_name(end));
        end
    else
      
        if strcmp(matches{i-1},'/')
            val = val / prefix(unit_name);
        else
            val = val * prefix(unit_name);
        end
        
    end
end


if val<=0 || val >=Inf% error dans units
    error('Unit in [%s] not known. Correct or add unit to ''unit.m''.',unit_name);
end

cache(unit_name)=val;

end

function val= prefix(unit_name)

val = 0;

if units( unit_name ) >0
    val = units( unit_name );

elseif units(unit_name(2:end)) >0 % une possibilité d'avoir un préfixe
        
    switch unit_name(1)
        
        case 'Y' ; val = 1e24; % yotta
        case 'Z' ; val = 1e21; % zetta
        case 'E' ; val = 1e18; % exa
        case 'P' ; val = 1e15; % péta
        case 'T' ; val = 1e12; % téra
        case 'G' ; val = 1e09; % giga
        case 'M' ; val = 1e06; % méga
        case 'k' ; val = 1e03; % kilo
        case 'h' ; val = 1e02; % hecto
            
        case 'd' ; val = 1e-1; % déci %% déca après
                                      
        case 'c' ; val = 1e-2; % centi
        case 'm' ; val = 1e-3; % milli
        case 'u' ; val = 1e-6; % micro
        case 'µ' ; val = 1e-6; % micro
        case 'n' ; val = 1e-9; % nano
        case 'p' ; val = 1e-12;% pico
        case 'f' ; val = 1e-15;% femto
        case 'a' ; val = 1e-18;% atto
        case 'z' ; val = 1e-21;% zepto
        case 'y' ; val = 1e-24;% yocto
            
        otherwise; val = 0;%1; warning('No prefix found');        
        
    end
 
    val = val * units(unit_name(2:end));
      
elseif units(unit_name(3:end)) >0 % déca
    val = units(unit_name(3:end))*1e+1; % déca
end
end

function val = units(unit_name)

%% Unités fondamentales
%  Système MKSA (ie SI)

metre       = 1;
kilogram    = 1;
second      = 1;
ampere      = 1;
kelvin      = 1;
mole        = 1;
candela     = 1;

radian      = 1;
steradian   = 1;


%% Units
switch unit_name
    
    % Length [L]
    case  'm' ; res = metre;           
    case  'Å' ; res = 1e-10             *unit('m');
    case 'ua' ; res = 149597870700      *unit('m');
    case 'pc' ; res = 3.0856775807e+16  *unit('m');
    case 'al' ; res = 9460730472580800  *unit('m');
    case 'NM' ; res = 1852              *unit('m');

    % Surface [L^2]
    case  'b'  ; res = 1.e-28*unit('m2');
    %case 'px'  ; res = 0.0000395706*unit('m2'); % 1440x900 @ 13.3"

    % Volume [L^3]
    case  'L' ; res = unit('m3')/1000;    
    case  'l' ; res = unit('m3')/1000;  

    % Angle
    case 'rad'; res = radian;
    case 'sr' ; res = steradian;
    case 'deg'; res = (3.14159265358979323846/180.0)*unit('rad');
    case '°'  ; res = unit('deg'); % alias deg (bogué en VBA d'origine, cf. RECONCILIATION.md §3.2)

    % Time [T]
    case  's' ; res = second;
    case 'yr' ; res = 31556926  *unit('s'); % to avoid ambiguity with Gy (Gray)
    case 'mn' ; res = 60        *unit('s');
    case 'min'; res = 60        *unit('s');
    case  'h' ; res = 3600      *unit('s');
    case  'j' ; res = 24        *unit('h');
    case  'a' ; res = 1         *unit('yr');
        
    % Speed [T^2]
    case  'c' ; res = phyc('c');
        
    % Frequency [T^-1]
    case  'Hz'; res = unit('1/s');
    case 'cpm'; res = unit('1/min');
    case 'cps'; res = unit('1/s');
    case 'rpm'; res = unit('1/min');
        
    % Energy [E]
    case  'J' ; res = 1000*unit('g.m2/s2');
    case 'cal'; res = 4.18400           *unit('J');
    case 'eV' ; res = 1.602176565e-19   *unit('J');
    case 'E_h'; res = const('E_h'); % Energie de Hartree

    % Electric charge [Q]
    case  'e' ; res = 1.602176565e-19   *units('C'); % positron charge
    case  'C' ; res = unit('A.s');

    % Electric current [Q][T^-1]
    case  'A' ; res = ampere; % ampere = 6.24150 e+9 * eplus/ns

    % Electric potential [E][Q^-1]
    case  'V' ; res = unit('J/C');%(units('eV')*1e6)/e;

    % Electric resistance [E][T][Q^-2]
    % ? -> O because of an incompatibility problem intern to Matlab
    case  'O' ; res = unit('V/A'); % ohm = 1.60217e-16*(MeV/eplus)/(eplus/ns)
    case 'ohm'; res = unit('V/A'); % ohm = 1.60217e-16*(MeV/eplus)/(eplus/ns)
    
    % Electric conductance [Q^2][T^-1][E^-1]
    case  'S' ; res = unit('A/V');
        
    % Electric capacitance [Q^2][E^-1]
    case  'F' ; res = unit('C/V'); % farad = 6.24150e+24 * eplus/Megavolt

    % Magnetic Flux [T][E][Q^-1]
    case  'Wb'; res = unit('V.s'); % weber = 1000*megavolt*ns

    % Magnetic Field [T][E][Q^-1][L^-2]
    case  'T' ; res = unit('V.s/m2'); % tesla =0.001*megavolt*ns/mm2
    case  'G' ; res = 100*units('T')*1e-6;

    % Mass [E][T^2][L^-2]
    case  'g' ; res = kilogram*1e-3;
    case  't' ; res = units('g')*1e+6;
    case  'u' ; res = 0;

    % Power [E][T^-1]
    case  'W' ; res = unit('J/s');

    % Force [E][L^-1]
    case  'N' ; res = unit('J/m');
        
    % Pressure [E][L^-3]
    case 'Pa' ; res = unit('N/m2');
    case 'bar'; res = unit('Pa')*100000;
    case 'atm'; res = unit('Pa')*101325;

    % Inductance [T^2][E][Q^-2]
    case  'H' ; res = unit('Wb/A'); % henry = 1.60217e-7*MeV*(ns/eplus)**2

    % Temperature
    case  'K' ; res = kelvin;
    case '°C' ; res = 1; warning('Cannot interpret °C, please convert first: K = (°C + 273.15)');
    case '°F' ; res = 1; warning('Cannot interpret °F, please convert first: K = (°F + 459.67) / 1.8');

    % Amount of substance
    case 'mol' ; res = mole;

    % Activity [T^-1]
    case  'Bq'; res = 1/units('s');
    case  'Ci'; res = 3.7e10*units('Bq');
        
    % Absorbed dose [L^2][T^-2]
    case  'Gy'; res = unit('J/kg'); %warning('Ambiguous with 1e9 year (Gy)');
    case  'Sv'; res = unit('Gy');
    case 'rem'; res = 1/100*unit('Sv');

    % Luminous intensity [I]
    case  'cd'; res = candela;

    % Luminous flux [I]
    case  'lm'; res = unit('cd.sr');

    % Illuminance [I][L^-2]
    case  'lx'; res = unit('lm/m2');

    % MISC
    case '%'  ; res = 1e-2;
    case 'ppm'; res = 1e-6;
    case '1'  ; res = 1;
    case '#'  ; res = 1;

	%% système impérial (UK)
    case 'in' ; res = 0.0254      *unit('m');  % inch (réactivée, cf. RECONCILIATION.md §3.2)
	case '"'  ; res = 1           *unit('in');
	case 'ft' ; res = 12          *unit('in'); % foot
	%case '`' ; res = 0.3048      *unit('m');
	case 'yd' ; res = 3           *unit('ft'); % yard
	case 'fur'; res = 220         *unit('yd'); % furlong
	case 'mi' ; res = 1760        *unit('yd'); % mile
        
	case 'cu in' ; res = 1        *unit('in3');   % cubic inc
	case 'cu ft' ; res = 1        *unit('ft3');   % cubic foot
	case 'cu yd' ; res = 1        *unit('yd3');   % cubic yard
	case 'fl oz' ; res = 28.41    *unit('ml');    % fluid ounce
	case 'pt'    ; res = 20       *unit('fl oz'); % pint
	case 'qt'    ; res = 2        *unit('pt');    % quart
	case 'gal'   ; res = 8        *unit('pt');    % gallon

	case 'gr'    ; res = 64.80    *unit('mg');    % grain
	case 'dr'    ; res = (27+11/32) *unit('gr');  % dram (corrigé, cf. RECONCILIATION.md §3.3 : "27*11/32" était un "+" manquant)
	case 'oz'    ; res = 16       *unit('dr');    % ounce
	case 'lb'    ; res = 16       *unit('oz');    % pound
	case 'st'    ; res = 14       *unit('lb');    % stone
        
	case 'pdl'   ; res = 0.1383    *unit('N');    % poundal - force required to accelerate a mass of one pound-mass by 1 ft/s2
	case 'lbf'   ; res = 4.448     *unit('N');    % pound force - force exerted on a mass of one pound due to gravity
	case 'hp'    ; res = 745.7     *unit('W');    % horsepower - power to raise 550 lb at the rate of 1 ft.s against gravity
	case 'BTU'   ; res = 1055      *unit('J');    % British thermal unit - energy required to raise the temperature of 1 lb liquid by 1 °F
	case '°R'    ; res = 1; warning('Cannot interpret °R, please convert first: K = (5/9 °R + 459.67) / 1.8');   % degree Rankine
    %
    
    %    
    otherwise ;  res=0;
    
end

%    if isnumeric(res)
%        val = value(res,0);
%    else
        val = res;
%    end

end