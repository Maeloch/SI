Function constante(nom As String) As Double

Select Case nom

    Case "pi"
        constante = 3.14159265358979
        
    Case "c"
        constante = 299792458 * unit("m/s")
           
    Case "h"
        constante = 6.62606896E-34 * unit("J.s")
        
    Case "hbar"
        constante = 1.054571628E-34 * unit("J.s")
        
    Case "e"
        constante = 1.602176487E-19 * unit("C")
        
    Case "epsilon0"
        constante = 1 / constante("mu0") / constante("c") ^ 2 ' unit("F/m")
        
    Case "mu0"
        constante = 4 * constante("pi") * 0.0000001 * unit("N/A2")
        
    Case "alpha"
        constante = constante("e") ^ 2 / (4 * constante("pi") * constante("epsilon0") * constante("hbar") * constante("c")) ' 1/137.03599911
    
    Case "kB"
        constante = 1.3806504E-23 * unit("J/K")
    
    Case "g"
        constante = 9.80665 * unit("m/s2")
    
    Case "G"
        constante = 6.67408E-11 * unit("m3/kg/s2")
        
    Case "NA"
        constante = 6.02214179E+23 * unit("1/mol")
    
    Case Else
        constante = 1
    
    End Select
    
