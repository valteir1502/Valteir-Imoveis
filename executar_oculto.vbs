Set WshShell = CreateObject("WScript.Shell")
If WScript.Arguments.Count >= 2 Then
    WshShell.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & WScript.Arguments(0) & """ -Mode " & WScript.Arguments(1) & " -Silent", 0, False
End If
