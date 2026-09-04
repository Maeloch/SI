'
' Fonctions pour la gestion des unités
'
' Utilisation :
' La valeur 80 litre par minute doit s'écrire : 80*unit("l/min")
' La valeur s'affichera alors en unité fondamentale (MKSA)
' Pour l'avoir dans le l'unité désirée, il suffit de diviser
' Ainsi 80 litre par minute en m3 par heure s'écrit :
' 80*unit("l/min")/unit("m3/h")
'
' Limitations
' - puissance entière entre 2 et 6
' - unité européennes standard et quelques impériales
' - pas de détection de faute d'unité : on peut convertir des Bq/m3 en hp/in sans problème
' - symboles produits : "." et "*" ; symbole rapport : "/".
' - attention aux températures. Convertir avant dans l'unité souhaitée (CtoF, CtoK, KtoC, KtoF, FtoC, FtoK).
'
' Version 1 - 02/03/2016 - G. DOUGNIAUX
' Version 2 - 22/02/2019 - G. DOUGNIAUX - Ajout de la fonction siread
'
'-----------------------------------------------------------------------------------------------
Function siread(number As String, Optional new_unit = "1") As Double

' 1. Extraire le nombre (il doit être unique, sinon le comportement sera étrange
num = Val(Replace(number, ",", "."))

' 2. Extraire l'unité de number
tmp = Split(Trim(number), " ")

u1 = Run("unit", tmp(UBound(tmp)))
u2 = Run("unit", new_unit)

' 3. Et on réassemble le tout
siread = num * u1 / u2

End Function


Private Function strsplit(ByVal istring, ByRef terms, ByRef matches) As Boolean

' traduction
Dim tmp As String
tmp = istring

' recherche des dimentions de terms et matches
Dim n As Integer
n = 0
For i = 1 To Len(istring)
    If mid(istring, i, 1) = "." Or mid(istring, i, 1) = "/" Or mid(istring, i, 1) = "*" Then
        n = n + 1
    End If
    
Next i
'N = Application.Min(N, 1)

' allocation des tableaux T et M
ReDim terms(n + 1)
ReDim matches(n)

' remplissage
n = 1
For i = 1 To Len(istring)

        If mid(istring, i, 1) = "." Or mid(istring, i, 1) = "/" Or mid(istring, i, 1) = "*" Then
            
            terms(n) = Left(tmp, i - (Len(istring) - Len(tmp)) - 1)
            tmp = Right(tmp, Len(tmp) - Len(terms(n)))
            matches(n) = Left(tmp, 1)
            tmp = Right(tmp, Len(tmp) - 1)
            n = n + 1
           
        End If

Next i
terms(n) = tmp
strsplit = True



End Function


Function unit(ByVal unit_name) As Double
'' Unités fondamentales

' La fonction prefix trouve le préfixe le cas échéant et en profite pour
' chercher l'unité qui correspond. Le nom est assez mal choisi... On gagne
' du temps de calcul en muxant les deux fonctions.
valeur = 0
bool = strsplit(unit_name, unit_names, matches)

unit_name = unit_names(1)

If mid(unit_name, Len(unit_name), 1) = "2" Or _
    mid(unit_name, Len(unit_name), 1) = "3" Or _
    mid(unit_name, Len(unit_name), 1) = "4" Or _
    mid(unit_name, Len(unit_name), 1) = "5" Or _
    mid(unit_name, Len(unit_name), 1) = "6" Then
'MsgBox Val(unit_name)
'If Val(unit_name) > 0 Then
    
    valeur = prefix(Left(unit_name, Len(unit_name) - 1)) ^ CDbl(Right(unit_name, 1))
Else

    valeur = prefix(unit_name)
    
End If

For i = 2 To UBound(unit_names)

    unit_name = unit_names(i)

    If mid(unit_name, Len(unit_name), 1) = "2" Or _
        mid(unit_name, Len(unit_name), 1) = "3" Or _
        mid(unit_name, Len(unit_name), 1) = "4" Or _
        mid(unit_name, Len(unit_name), 1) = "5" Or _
        mid(unit_name, Len(unit_name), 1) = "6" Then
        
        If matches(i - 1) = "/" Then
            valeur = valeur / prefix(Left(unit_name, Len(unit_name) - 1)) ^ CDbl(Right(unit_name, 1))
        Else
            valeur = valeur * prefix(Left(unit_name, Len(unit_name) - 1)) ^ CDbl(Right(unit_name, 1))
        End If
    Else
      
        If matches(i - 1) = "/" Then
            valeur = valeur / prefix(unit_name)
        Else
            valeur = valeur * prefix(unit_name)
        End If
        
    End If
Next i


If valeur <= 0 Then 'Or valeur >= Inf Then ' error dans units
    Error ("Unit in " & unit_name & " not known. Correct or add unit to unit.m.")
End If

unit = valeur

End Function

Function prefix(ByVal unit_name) As Double

valeur = 0

If units(unit_name) > 0 Then
    
    valeur = units(unit_name)

ElseIf units(Right(unit_name, Len(unit_name) - 1)) > 0 Then  ' une possibilité d avoir un préfixe
        
    Select Case mid(unit_name, 1, 1)
        
        Case "Y"
            valeur = 1E+24 ' yotta
        Case "Z"
            valeur = 1E+21 ' zetta
        Case "E"
            valeur = 1E+18 ' exa
        Case "P"
            valeur = 1E+15 ' péta
        Case "T"
            valeur = 1000000000000# ' téra
        Case "G"
            valeur = 1000000000# ' giga
        Case "M"
            valeur = 1000000# ' méga
        Case "k"
            valeur = 1000# ' kilo
        Case "h"
            valeur = 100# ' hecto
        Case "d"
            valeur = 0.1  ' déci, déca après
        Case "c"
            valeur = 0.01 ' centi
        Case "m"
            valeur = 0.001 ' milli
        Case "u"
            valeur = 0.000001 ' micro
        Case "µ"
            valeur = 0.000001 ' micro
        Case "n"
            valeur = 0.000000001 ' nano
        Case "p"
            valeur = 0.000000000001 ' pico
        Case "f"
            valeur = 0.000000000000001 ' femto
        Case "a"
            valeur = 1E-18 ' atto
        Case "z"
            valeur = 1E-21 ' zepto
        Case "y"
            valeur = 1E-24 ' yocto
        Case Else
            valeur = 0 ' 1; warning('No prefix found');
        
    End Select
 
    valeur = valeur * units(Right(unit_name, Len(unit_name) - 1))
      
ElseIf units(Right(unit_name, Len(unit_name) - 2)) > 0 Then ' déca
    valeur = units(Right(unit_name, Len(unit_name) - 2)) * 10# ' déca

End If

prefix = valeur

End Function

Private Function units(ByVal unit_name) As Double

'' Unités fondamentales
'  Système MKSA (ie SI)

metre = 1
kilogram = 1
seconde = 1
ampere = 1
kelvin = 1
mole = 1
candela = 1
radian = 1
steradian = 1

'' Constantes fondamentales

c_Pi = 3.14159265358979
c_C = 299792458
c_E = 1.602176487E-19


'' Units
Select Case unit_name

    ' No unit
    Case "1"
        res = 1
    Case "#"
        res = 1
    Case "%"
        res = 0.01
    Case "‰"
        res = 0.001
        
    ' Length [L]
    Case "m"
        res = 1
    Case "Å"
        res = 0.0000000001 * unit("m")
    Case "UA"
        res = 149597870700# * unit("m")
    Case "pc"
        res = 648000 / Pi * unit("UA")
    Case "al"
        res = c_C * unit("yr") * unit("m")
    Case "NM"
        res = 1852 * unit("m")

    ' Surface [L^2]
    Case "b"
        res = 1E-28 * unit("m2")

    ' Volume [L^3]
    Case "L"
        res = unit("m3") / 1000
    Case "l"
        res = unit("m3") / 1000

    ' Angle
    Case "rad"
        res = radian
    Case "sr"
        res = steradian
    Case "deg"
        res = (c_Pi / 180#) * unit("rad")
    Case "°"
        valeur = units("deg")

    ' Time [T]
    Case "s"
        res = seconde
    Case "yr"
        res = 31556926 * unit("s") ' 'valeur recommandée LNHB 'yr to avoid ambiguity with Gy (Gray)
    Case "mn"
        res = 60 * unit("s")
    Case "min"
        res = 60 * unit("s")
    Case "h"
        res = 3600 * unit("s")
    Case "j"
        res = 24 * unit("h")
    Case "a"
        res = 1 * unit("yr")
    Case "mt" 'mois
        res = 1 / 12 * unit("yr")
        
    ' Speed [T^2]
    Case "c"
        res = c_C * unit("m/s")
        
    ' Frequency [T^-1]
    Case "Hz"
        res = unit("1/s")
    Case "cps"
        res = unit("1/s")
    Case "cpm"
        res = unit("1/min")
        
    ' Energy [E]
    Case "J"
        res = unit("kg.m2/s")
    Case "cal"
        res = 4.184 * unit("J")
    Case "eV"
        res = c_E * unit("J")
    Case "E_h"
        res = 4.35974434E-18 * unit("J") ' Energie de Hartree

    ' Electric charge [Q]
    Case "e"
        res = c_E  ' positron charge
    Case "C"
        res = unit("A.s")

    ' Electric current [Q][T^-1]
    Case "A"
        res = ampere ' ampere = 6.24150 e+9 * eplus/ns

    ' Electric potential [E][Q^-1]
    Case "V"
        res = unit("J/C") '(units("eV")*1e6)/e

    ' Electric resistance [E][T][Q^-2]
    ' \Omega -> O because of an incompatibility problem intern to Matlab, Excel, ...
    Case "O"
        res = unit("ohm")
    Case "ohm"
        res = unit("V/A") ' ohm = 1.60217e-16*(MeV/eplus)/(eplus/ns)
    
    ' Electric conductance [Q^2][T^-1][E^-1]
    Case "S"
        res = unit("A/V")
        
    ' Electric capacitance [Q^2][E^-1]
    Case "F"
        res = unit("C/V") ' farad = 6.24150e+24 * eplus/Megavolt

    ' Magnetic Flux [T][E][Q^-1]
    Case "Wb"
        res = unit("V.s") ' weber = 1000*megavolt*ns

    ' Magnetic Field [T][E][Q^-1][L^-2]
    Case "T"
        res = unit("V.s/m2") ' tesla =0.001*megavolt*ns/mm2
    Case "G"
        res = 100 * unit("T") * 0.000001

    ' Mass [E][T^2][L^-2]
    Case "g"
        res = kilogram * 0.001
    'Case "t"
        'RES = unit("g") * 1000000#
    'Case "u" res = 0

    ' Power [E][T^-1]
    Case "W"
        res = unit("J/s")

    ' Force [E][L^-1]
    Case "N"
        res = unit("J/m")
    Case "dyn"
        res = 0.0001 * unit("N")
        
    ' Pressure [E][L^-3]
    Case "Pa"
        res = unit("N/m2")
    Case "bar"
        res = unit("Pa") * 100000
    Case "atm"
        res = unit("Pa") * 101325
    Case "Torr"
        res = unit("Pa") * 133.322368
    Case "mmHg"
        res = unit("Torr")
    Case "mmH2O"
        res = 0.00009678409677 * unit("atm")
    Case "psi"
        res = 6894.76 * unit("Pa")

    ' Inductance [T^2][E][Q^-2]
    Case "H"
        res = unit("Wb/A") ' henry = 1.60217e-7*MeV*(ns/eplus)**2

    ' Temperature
    Case "K"
        res = kelvin
    'case "°C"  res = 1 warning("Cannot interpret °C, please convert first: K = (°C + 273.15)")
    'case "°F"  res = 1 warning("Cannot interpret °F, please convert first: K = (°F + 459.67) / 1.8")

    ' Amount of substance
    Case "mol"
        res = mole

    ' Activity [T^-1]
    Case "Bq"
        res = 1 / unit("s")
    Case "Ci"
        res = 37000000000# * unit("Bq")
        
    ' Absorbed dose [L^2][T^-2]
    Case "Gy"
        res = unit("J/kg") 'warning("Ambiguous with 1e9 year (Gy)")
    Case "Sv"
        res = unit("Gy")
    Case "rem"
        res = 1 / 100 * unit("Sv")

    ' Luminous intensity [I]
    Case "cd"
        res = candela

    ' Luminous flux [I]
    Case "lm"
        res = unit("cd.sr")

    ' Illuminance [I][L^-2]
    Case "lx"
        res = unit("lm/m2")

    ' MISC
    'Case "'"   "res = 0.01
    Case "ppm"
        res = 0.000001
    Case "1"
        res = 1

    '' système impérial (UK)
    Case "cfm"
        res = 28.3168 * unit("l/min") ' cubic feet per minute
    Case "in"
        res = 0.0254 * unit("m")      ' inch
'    'case """   res = 1           *unit("in")
    Case "ft"
        res = 12 * unit("in")         ' foot
'    'case "`"  res = 0.3048       *unit("m")
    Case "yd"
        res = 3 * unit("ft")          ' yard
    Case "fur"
        res = 220 * unit("yd")        ' furlong
    Case "mi"
        res = 1760 * unit("yd")       ' mile
    Case "cu in"
        res = 1 * unit("in3")         ' cubic inc
    Case "cu ft"
        res = 1 * unit("ft3")         ' cubic foot
    Case "cu yd"
        res = 1 * unit("yd3")         ' cubic yard
    Case "fl oz"
        res = 28.413 * unit("ml")      ' fluid ounce
    Case "pt"
        res = 20 * unit("fl oz")      ' pint
    Case "qt"
        res = 2 * unit("pt")          ' quart
    Case "gal"
        res = 8 * unit("pt")          ' gallon

    Case "gr"
        res = 64.8 * unit("mg")       ' grain
    Case "dr"
        res = 27 * 11 / 32 * unit("gr") ' dram
    Case "oz"
        res = 28.349523125 * unit("g")   ' ounce
    Case "lb"
        res = 16 * unit("oz")         ' pound
'    Case "st"
'        res = 14 * unit("lb")         ' stone
'    Case "pdl"
'        res = 0.1383 * unit("N")      ' poundal - force required to accelerate a mass of one pound-mass by 1 ft/s2
'    Case "lbf"
'        res = 4.448 * unit("N")       ' pound force - force exerted on a mass of one pound due to gravity
    Case "hp"
        res = 745.7 * unit("W")       ' horsepower - power to raise 550 lb at the rate of 1 ft.s against gravity
'    Case "BTU"
'        res = 1055 * unit("J")        ' British thermal unit - energy required to raise the temperature of 1 lb liquid by 1 °F
'    'case "°R" res = 1 warning("Cannot interpret °R, please convert first: K = (5/9 °R + 459.67) / 1.8")   " degree Rankine
    '
    
    '
    Case Else
        res = 0
    
End Select

units = res

End Function

'' TEMPERATURES
Function CtoK(T_celcius As Double) As Double
    CtoK = Application.Max(T_celcius + 273.15, 0)
End Function
Function CtoF(T_celcius As Double) As Double
    CtoF = 9 / 5 * T_celcius + 32
End Function
Function FtoC(T_fahrenheit As Double) As Double
    FtoC = (T_fahrenheit - 32) * 5 / 9
End Function
Function FtoK(T_fahrenheit As Double) As Double
    FtoK = CtoK(FtoC(T_fahrenheit))
End Function
Function KtoC(T_kelvin As Double) As Double
    KtoC = T_kelvin - 273.15
End Function
Function KtoF(T_kelvin As Double) As Double
    KtoF = CtoF(KtoC(T_kelvin))
