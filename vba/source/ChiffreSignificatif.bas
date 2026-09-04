' Cf. Note technique LNHB/04-13
' Arrondissage des résultats de mesure - Nombre de chiffres significatifs
' M. M. Bé, P. Blanchis, C. Dulieu
'
' Retourne les valeurs arrondis d'un résultat ou de son incertitude en
' fonction de son incertitude pour un facteur d'arrondissage de 5

Function nb_chif(incertitude)
    nb_chif = -1 - Int(Application.Log(incertitude / 50))
End Function

Private Function toFrench(str As Variant) As Variant
    toFrench = Replace(str, ",", " ")
    toFrench = Replace(toFrench, ".", ",")
End Function

' ACCESSEURS
Private Function VALUE(valeur)
    If TypeName(valeur) = "Range" Then
        VALUE = valeur(1, 1)
    ElseIf IsNumeric(valeur) Then
        VALUE = valeur
    Else
        VALUE = valeur(LBound(valeur))
    End If
End Function
Private Function UNCER(valeur)
UNCER = 0
    If TypeName(valeur) = "Range" Then
        If valeur.Rows.Count + valeur.Columns.Count = 3 Then
            UNCER = valeur(valeur.Rows.Count, valeur.Columns.Count)
        End If
    ElseIf IsNumeric(valeur) Then
        UNCER = 0
    ElseIf UBound(valeur) >= 2 Then
            UNCER = valeur(UBound(valeur) - 1)
            If UNCER = VALUE(valeur) Then
                UNCER = 0
            End If
    End If
End Function

Function res_round(resultat, incertitude, Optional facon = 0, Optional elargissement = 1, Optional ecrire_k = False, Optional unite = "") As Variant


If unite = "non" Then
    unite = ""
Else
    unite = " " & unite
End If


n = nb_chif(incertitude)
v = Application.Round(resultat, n)
u = Application.RoundUp(elargissement * incertitude, n)



If facon = 0 Then
        Dim r(1) As String
        r(0) = toFrench(Application.Fixed(v, n))
        r(1) = toFrench(Application.Fixed(u, n))
        
    res_round = r
    
ElseIf facon = 1 Then

    res_round = Application.Fixed(v, n) & " (" + Application.Fixed(u * 10 ^ n, 0) & ")"
    
    If ecrire_k Then
        res_round = res_round & " (k=" & elargissement & ")"
    End If
    
    res_round = toFrench(res_round & unite)
    
ElseIf facon = 2 Then

    res_round = Application.Fixed(v, n) & " ± " & Application.Fixed(u, n)

    If ecrire_k Then
        res_round = res_round & " (k=" & elargissement & ")"
    End If
    
    res_round = toFrench(res_round & unite)
    
'End If
ElseIf facon = -1 Then

    res_round = toFrench(Application.Fixed(v, n))
   
ElseIf facon = -2 Then

    res_round = toFrench(Application.Fixed(u, n))
    
End If

End Function

Function significande(valeur As Double, Optional incertitude = 0, Optional multiple_de_trois = False) As Variant
    
    Dim r(2) As Double
    
If valeur <> 0 Then

    r(0) = valeur
    r(2) = 0
    If WorksheetFunction.IsLogical(incertitude) Then
        multiple_de_trois = incertitude
        r(1) = 0
    Else
        r(1) = incertitude
    End If

    If Not multiple_de_trois Then
    
        While r(0) >= 10
            r(0) = r(0) / 10
            r(2) = r(2) + 1
        Wend
        
        While r(0) <= 1
            r(0) = r(0) * 10
            r(2) = r(2) - 1
        Wend
    
    Else
    
        While r(0) >= 1000
            r(0) = r(0) / 1000
            r(2) = r(2) + 3
        Wend
        
        While r(0) <= 1
            r(0) = r(0) * 1000
            r(2) = r(2) - 3
        Wend
    
    End If
    
    r(1) = r(1) * Application.Power(10, -r(2))

End If

significande = r

End Function

Function exposant(valeur As Double, Optional multiple_de_trois = False) As Variant

    exposant = Application.Index(significande(valeur, 0, multiple_de_trois), 3)

End Function




Function prefixe(puissance) As String

prefixe = ""

Select Case Application.Power(10, puissance)
        
        Case 1E+24
            prefixe = "Y" ' yotta
        Case 1E+21
            prefixe = "Z" ' zetta
        Case 1E+18
            prefixe = "E" ' exa
        Case 1E+15
            prefixe = "P" ' péta
        Case 1000000000000#
            prefixe = "T" ' téra
        Case 1000000000#
            prefixe = "G" ' giga
        Case 1000000#
            prefixe = "M" ' méga
        Case 1000#
            prefixe = "k" ' kilo
        Case 100#
            prefixe = "h" ' hecto
        Case 10
            prefixe = "da"  ' déca
        Case 0.1
            prefixe = "d"  ' déci
        Case 0.01
            prefixe = "c" ' centi
        Case 0.001
            prefixe = "m" ' milli
        Case 0.000001
            prefixe = "µ" ' micro
        Case 0.000000001
            prefixe = "n" ' nano
        Case 0.000000000001
            prefixe = "p" ' pico
        Case 0.000000000000001
            prefixe = "f" ' femto
        Case 1E-18
            prefixe = "a" ' atto
        Case 1E-21
            prefixe = "z" ' zepto
        Case 1E-24
            prefixe = "y" ' yocto
        Case Else
            prefixe = ""
        
    End Select
    
End Function


Function bestUnit(valeur As Double, incertitude As Double, unite As String, Optional facon = 2, Optional elargissement = 1, Optional ecrire_k = True)

If incertitude <= 0 Then
    incertitude = valeur * 0.05
End If

If unite = "" Then
    unite = "#"
End If


T1 = significande(valeur * unit(unite), incertitude * unit(unite), True)

T2 = prefix(unite)

If T2 = 1 Then
    u = unite
ElseIf T2 = 10 Then
    u = Right(unite, Application.Max(Len(unite) - 2, 1))
Else
    u = Right(unite, Application.Max(Len(unite) - 1, 1))
End If

'' error from kg, because base unit for mass is kg
If Right(u, 1) = "g" Then
    T1(2) = T1(2) + 3
End If
If u = "kg" Then
    u = "g"
End If

If facon > 0 And ecrire_k Then
    bestUnit = res_round(T1(0), T1(1), facon, elargissement, False) & " " & prefixe(T1(2)) & u & " (k=" & elargissement & ")"
Else
    bestUnit = res_round(T1(0), T1(1), facon, elargissement, False) & " " & prefixe(T1(2)) & u
End If
    

End Function
