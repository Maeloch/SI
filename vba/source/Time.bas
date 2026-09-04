 Function LocalToUTC(Optional LocalTime As Date) As Date
    '''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
    ' ConvertLocalToUTC
    ' This function returns the UTC based on LocalTime, if provided.
    ' If LocalTime is not equal to 0, the UTC corresponding to LocalTime
    ' is returned. If LocalTime is 0, the UTC corresponding to the local
    ' time is returned. Since UTC isn't affected by DST, we need to
    ' subtract 1 hour if we are presently in UTC.
    '''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
    Dim T As Date
    Dim TZI As TIME_ZONE_INFORMATION
    Dim DST As TIME_ZONE
    Dim UTC As Date
    
    If LocalTime <= 0 Then
        T = Now
    Else
        T = StartTime
    End If
    DST = GetTimeZoneInformation(TZI)
    UTC = T + TimeSerial(0, TZI.Bias, 0) - IIf(DST = TIME_ZONE_DAYLIGHT, TimeSerial(1, 0, 0), 0)
    LocalToUTC = UTC
    
End Function
