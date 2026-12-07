Set WshShell = CreateObject("WScript.Shell")
If WScript.Arguments.Count > 0 Then
    WshShell.Run """" & WScript.Arguments(0) & """ /silent", 0, False
End If
