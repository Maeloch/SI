' Tableau des lesttres de l'alphabet
Function ALPHABET(ByVal position As Integer) As String

    Dim tableau As String
    tableau = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    
    If (position = 0) Then
        position = 26
    End If
    
    ALPHABET = mid(tableau, position, 1)

End Function


' Convertion de l'adresse en lettre d'une colone en numéro de colonne
Function columnToNum(letter As Range)

    nbcar = Len(letter.VALUE)
    
    Dim tableau As String
    tableau = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    
    If (nbcar = 1) Then
    
        columnToNum = InStr(1, tableau, letter)
    ElseIf (nbcar = 2) Then
    
    
        columnToNum = InStr(1, tableau, Left(letter, 1)) * 26 + InStr(1, tableau, Right(letter, 1))
        
    ElseIf (nbcar = 3) Then
    
    
        columnToNum = InStr(1, tableau, Left(letter, 1)) * 26 * 26 + InStr(1, tableau, Left(Right(letter, 2), 1)) * 26 + InStr(1, tableau, Right(letter, 1))
        
    Else
        columnToNum = 0
        
    End If

End Function
' Convertion de l'adresse en chiffre d'une colone en lettre
Function columnToLetter(ByVal number As Integer)
    
    ref = 26
    number = number - 1
    
    d = number / ref
    r = number - (ref * (number \ ref))
    q = Application.Quotient(number, ref)
    
    If number = -1 Then
        columnToLetter = "#VALEUR!"
        Exit Function
    End If
    
    
    If q = 0 Then
        columnToLetter = ALPHABET(r + 1)
    Else
        columnToLetter = ALPHABET(q) & ALPHABET(r + 1)
    End If

End Function
