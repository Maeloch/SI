function [val,unc] = phyc(symbol_name)

unc = 0;
switch symbol_name
    
    % Universal constants
    % Pi
    case  'pi';     val = value(3.14159265358979323846)*unit('1'); 
    % Speed of light
    case 'c'  ;     val = value(2.99792458e+8)*unit('m/s');
    % Planck constants
    case 'h'  ;     val = value(4.135667516e-15,0.000000091e-15)*unit('eV/s');
                    unc = 0.000000091e-15*unit('eV/s');
    case 'hbar';    val = phyc('h')/(2*phyc('pi'));
    % gravity
    case 'G' ;      val = value(6.67384e-11,0.00080e-11)*unit('m3/kg/s2');
                    unc = 0.00080e-11*unit('m3/kg/s2');
                    
    % Planck's natural units
    % Planck length Length (L)
    case 'P_L';     val = sqrt(phyc('hbar')*phyc('G')/phyc('c')^3); % 1.616199e-35*unit('m');
                    unc = 0.000097e-35*unit('m');
    % Planck mass	Mass (M)
    case 'P_M';     val = sqrt(phyc('hbar')*phyc('c')/phyc('G')); % 2.17651e-8*unit('kg');
                    unc = 0.00013e-8*unit('kg');
    % Planck time	Time (T)
    case 'P_T';     val = sqrt(phyc('hbar')*phyc('G')/phyc('c')^5); % 5.39106e-44*unit('s');
                    unc = 0.00032e-44*unit('s');
    % Planck charge	Electric charge (Q)
    case 'P_Q';     val = sqrt(4*phyc('pi')*phyc('epsilon0')*phyc('hbar')*phyc('c')); % 1.875545956e-18*unit('C');
                    unc = 0.000000041e-18*unit('C');
    % Planck temperature	Temperature (K)
    case 'P_K';     val = sqrt(phyc('hbar')*phyc('c')^5/(phyc('G')*phyc('kB')^2)); % 1.416833e32*unit('K');
                    unc = 0.000085e32*unit('K'); 
    
	% Electromagnetic constants
    % magnetic constant (vacuum permeability)
    case 'mu0' ;    val = 4*phyc('pi')*1e-7 * unit('V.s/A2/s2');
    % electric constant (vacuum permittivity)
    case 'epsilon0';val = 1/(phyc('c')^2*phyc('mu0'));
    % characteristic impedance of vacuum
    case 'Z0' ;     val = phyc('c')*phyc('mu0');
    % Coulomb's constant
    case 'ke'  ;    val = 1/(4*phyc('pi')*phyc('epsilon0'));
    % elementary charge
    case 'e';       val = value(1.602176565e-19,0.000000035e-19)*unit('C');
                    unc = 0.000000035e-19*unit('C');
    % Bohr magneton
    case 'muB';     val = phyc('e')*phyc('hbar')/(2*phyc('me')); % 927.400968e-26 J/T
                    unc =   0.000020e-26*unit('J/T');
    % conductance quantum
    case 'G0';      val = 2*phyc('e')^2/phyc('h'); % 7.7480917346e-5 S
                    unc = 0.0000000025e-5*unit('S');
    % Josephson constant
    case 'KJ' ;     val = 2*phyc('e')/phyc('h'); % 4.83597870e14 Hz/V
                    unc = 0.00000011e14*unit('Hz/V');
    % magnetic flux quantum
    case 'phi0';    val = 1/phyc('KJ'); % 2.067833758e-15*unit('Wb');
                    unc = 0.000000046e-15*unit('Wb');
    % nuclear magneton
    case 'muN';     val = phyc('KJ')*phyc('h')^2/(8*phyc('pi')*phyc('mp'));% 5.05078353e-27*unit('J/T');
                    unc = 0.00000011e-27*unit('J/T');
    % von Klitzing constant
    case 'R_K';     val = phyc('h')/phyc('e')^2; % 25812.8074434*unit('O');
                    unc =     0.0000084*unit('O');

    % Atomic and nuclear constant
    % Bohr radius
    case 'a0';      val = phyc('alpha')/(4*phyc('pi')*phyc('Ry')); % 5.2917721092e-11*unit('m');
                    unc = 0.0000000017e-11*unit('m');
    % classical electron radius
    case 're';      val = phyc('e')^2/(4*phyc('pi')*phyc('epsilon0')*phyc('me')*phyc('c')^2); % 2.8179403267e-15*unit('m');
                    unc = 0.0000000027e-15*unit('m');
    % electron mass
    case 'me';      val = value(9.10938291e-31,0.00000040e-31)*unit('kg');
                    unc = 0.00000040e-31*unit('kg');
    % Fermi coupling constant
    case 'GF';      val = value(1.166364e-5,0.000005e-5)*unit('1/GeV2')*(phyc('hbar')*phyc('c'))^3;
                    unc = 0.000005e-5*unit('1/GeV2');
    % fine-structure constant
    case 'alpha';   val = phyc('e')^2/(4*phyc('pi')*phyc('epsilon0')*phyc('hbar')*phyc('c')); % 7.2973525698e-3*unit('1');
                    unc = 0.0000000024e-3*unit('1');
    % Hartree energy
    case 'E_h';     val = 2*phyc('Ry')*phyc('h')*phyc('c'); % 4.35974434e-18*unit('J');
                    unc = 0.00000019e-18*unit('J');
    % proton mass
    case 'mp';      val = value(1.672621777e-27,0.000000074e-27)*unit('kg');
                    unc = 0.000000074e-27*unit('kg');
    % quantum of circulation
    case 'qc';      val = phyc('h')/(2*phyc('me'));%3.6369475520e-4*unit('m2/s');
                    unc = 0.0000000024e-4*unit('m2/s');
    % Rydberg constant
    case 'Ry' ;     val = phyc('alpha')^2*phyc('me')*phyc('c')/(2*phyc('h')); % 10973731.568539*unit('1/m');
                    unc =        0.000055*unit('1/m');
    % Thomson cross section
    case 'Tc' ;     val = (8*phyc('pi')/3)*phyc('re')^2; % 6.652458734e-29*unit('m2');
                    unc = 0.000000013e-29*unit('m2');

    % Physico-chemical constants
    % atomic mass unit              
    case 'amu';     val = value(931.494061,0.000021)*unit('MeV');
                    unc =   0.000021*unit('MeV');
    % Atomic mass constant (amu/c2)
    case 'amc';     val = value(1.660538921e-27,0.000000073e-27)*unit('kg');
                    unc = 0.000000073e-27*unit('kg');
    % Avogadro's number
    case 'NA';      val = value(6.02214129e23,0.00000027e23)*unit('1/mol');
                    unc = 0.00000027e23*unit('1/mol');
    % Boltzmann constant
    case 'kB';      val = phyc('R')/phyc('NA'); % 1.3806488e-23*unit('J/K');
                    unc = 0.0000013e-23*unit('J/K');
    % Faraday constant
    case 'F';       val = phyc('NA')*phyc('e'); % 96485.3365*unit('C/mol');
                    unc =     0.0021*unit('C/mol');
    % gas constant
    case 'R';       val = value(8.3144621,0.0000075)*unit('J/K/mol');
                    unc = 0.0000075*unit('J/K/mol');
    % Stefan-Boltzmann constant
    case 'sigma';   val = phyc('pi')^2*phyc('kB')^4/(60*phyc('hbar')^3*phyc('c')^2); % 5.670373e-8*unit('W/m2/K4');
                    unc = 0.000021e-8*unit('W/m2/K4');
    % Wien displacement law constant
    case 'b' ;      val = value(2.8977721e-3,0.0000026e-3)*unit('m.K');
                    unc = 0.0000026e-3*unit('m.K');
                    
    % Missing constants            
    % Earth acceleration
    case 'g';       val = value(9.80665)*unit('m/s2');
    % standard atmosphere
    case 'atm';     val = value(101325)*unit('Pa');
    % molar mass constant
    case 'Mu';      val = value(1)*unit('kg/mol');
        
                    
    otherwise ; error('Symbol [%s] not known. Correct or add it to ''symbol.m''.',symbol_name);
end

%res=val.n;
end


% %
% electron_charge = - eplus; % see SystemOfUnits.h
% e_squared = eplus * eplus;
% 
% %
% % amu_c2 - atomic equivalent mass unit
% %        - AKA, unified atomic mass unit (u)
% % amu    - atomic mass unit
% %
% electron_mass_c2 = 0.510998910 * MeV;
% proton_mass_c2   = 938.272013 * MeV;
% neutron_mass_c2  = 939.56536 * MeV;
% amu_c2           = 931.494028 * MeV;
% amu              = amu_c2/c_squared;
% 
% %
% % permeability of free space mu0    = 2.01334e-16 Mev*(ns*eplus)^2/mm
% % permittivity of free space epsil0 = 5.52636e+10 eplus^2/(MeV*mm)
% %
% mu0      = 4*pi*1.e-7 * henry/m;
% epsilon0 = 1./(c_squared*mu0);
% 
% %
% % electromagnetic coupling = 1.43996e-12 MeV*mm/(eplus^2)
% %
% elm_coupling           = e_squared/(4*pi*epsilon0);
% fine_structure_const   = elm_coupling/hbarc;
% classic_electr_radius  = elm_coupling/electron_mass_c2;
% electron_Compton_length = hbarc/electron_mass_c2;
% Bohr_radius = electron_Compton_length/fine_structure_const;
% 
% alpha_rcl2 = fine_structure_const...
%                       *classic_electr_radius...
%                       *classic_electr_radius;
% 
% twopi_mc2_rcl2 = twopi*electron_mass_c2...
%                       *classic_electr_radius...
%                       *classic_electr_radius;
% %
% %
% %
% k_Boltzmann = 8.617343e-11 * MeV/kelvin;
% 
% %
% %
% %
% STP_Temperature = 273.15*kelvin;
% STP_Pressure    = 1.*atmosphere;
% kGasThreshold   = 10.*mg/cm3;
% 
% %
% %
% %
% universe_mean_density = 1.e-25*g/cm3;
% 
% %
% %
% %