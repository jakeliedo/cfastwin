' CFast Win7e - MPC-HC Video Background
' Modified from OPSA Starter.vbs v8.0
' Purpose: Boot directly to fullscreen looping video (Dragon-Tiger Baccarat display)
' ---------------------------------------------------------------------------------

' === CONFIGURATION - edit these values ===
inifile      = "D:\Data\Startup.ini"
paraminifile = "D:\Data\param.ini"

videoFile    = "D:\video\background.mp4"      ' Path to background video on D: partition
fileToRun    = "C:\Programs\MPC-HC\mpc-hc64.exe"
fileToRunParams = "/fullscreen /loop /no-osd"

displayChanger = "dc.exe"

outputFile   = "D:\StartupLogs\startupLog.txt"
debugOutputScreen = true
debugOutputFile   = true
' ==========================================

Set WshShell = wscript.CreateObject("WScript.Shell")
Set FS       = CreateObject("Scripting.FileSystemObject")

' Wait for D: drive
Count = 0
wscript.echo "Checking for D: drive..."
While Not FS.DriveExists("d")
    wscript.Sleep(1000)
    Count = Count + 1
    If Count Mod 60 = 0 Then
        wscript.echo "D: not found after " & Count \ 60 & " min"
    End If
Wend

' Open log
If debugOutputFile Then
    On Error Resume Next
    Set outputFileHandle = FS.OpenTextFile(outputFile, 8, true, 0)
    If Err.Number > 0 Then
        debugOutputFile = false
    End If
    On Error GoTo 0
End If

DebugOutput vbCrLf & "=== CFast startup " & Now & " ===", 0

' Read config
If FS.FileExists(inifile) Then
    playstationID  = GetPlaystationID(inifile)
    LAN2_IP        = GetINIString("machine", "LAN2_IP",      "", inifile)
    LAN2_netmask   = GetINIString("machine", "LAN2_netmask", "", inifile)
    LAN2_GW        = GetINIString("machine", "LAN2_GW",      "", inifile)
Else
    DebugOutput "WARNING: " & inifile & " not found, using playstationID=0", 0
    playstationID = 0
    LAN2_IP = "" : LAN2_netmask = "" : LAN2_GW = ""
End If

' Set display resolution/position
changeDisplay

' Set IP
If playstationID > 0 And playstationID <= 230 Then
    LAN_IP      = "192.168.1." & (20 + playstationID)
    LAN_netmask = "255.255.255.0"
    LAN_GW      = "192.168.1.254"
    DebugOutput "Setting IP: " & LAN_IP, 0
    Set p = WshShell.exec("cscript c:\startup\setIP.vbe LAN " & LAN_IP & " " & LAN_netmask & " " & LAN_GW)
    While p.Status = 0 : wscript.Sleep 1000 : Wend

    If LAN2_IP <> "" Then
        Set p = WshShell.exec("cscript c:\startup\setIP.vbe LAN2 " & LAN2_IP & " " & LAN2_netmask & " " & LAN2_GW)
        While p.Status = 0 : wscript.Sleep 1000 : Wend
    End If

    SetArpAddresses
Else
    DebugOutput "playstationID=" & playstationID & " - skipping IP setup", 0
End If

' Launch MPC-HC with video
If Not FS.FileExists(fileToRun) Then
    DebugOutput "ERROR: MPC-HC not found at " & fileToRun, 5000
    WshShell.Run "c:\WINDOWS\system32\shutdown.exe /r /f /t 30", 1, false
    WScript.Quit
End If

If Not FS.FileExists(videoFile) Then
    DebugOutput "ERROR: Video not found at " & videoFile, 5000
    WshShell.Run "c:\WINDOWS\system32\shutdown.exe /r /f /t 30", 1, false
    WScript.Quit
End If

DebugOutput "Launching: " & fileToRun & " " & Chr(34) & videoFile & Chr(34) & " " & fileToRunParams, 0
WshShell.Run Chr(34) & fileToRun & Chr(34) & " " & Chr(34) & videoFile & Chr(34) & " " & fileToRunParams, 1, false

If debugOutputFile Then outputFileHandle.close

' ===========================================================================
Function changeDisplay()
    displayParameters = GetINIString("machine", "displayParameters", "", inifile)
    If displayParameters <> "" Then
        DebugOutput "Display: " & displayParameters, 0
        wscript.Sleep 2000
        WshShell.Run displayChanger & " " & displayParameters, 1, false
        wscript.Sleep 2000
    End If
End Function

Function SetArpAddresses()
    DebugOutput "Setting ARP...", 0
    delay = GetARPDelay(paraminifile)
    wscript.Sleep delay
    For i = 1 To 20
        mac = GetINIString("machine", "MAC" & i, "", paraminifile)
        If mac <> "" Then
            WshShell.exec("cscript c:\startup\setARP.vbe " & i & " " & mac)
        End If
    Next
    wscript.Sleep GetIPDelay(paraminifile)
End Function

Function GetPlaystationID(f)
    v = GetINIString("machine", "playstationID", "0", f)
    If Not IsNumeric(v) Then v = 0
    v = CInt(v)
    If v < 1 Or v > 230 Then v = 0
    GetPlaystationID = v
End Function

Function GetARPDelay(f)
    v = GetINIString("machine", "ARPDelay", "10000", f)
    If Not IsNumeric(v) Then v = 10000
    GetARPDelay = CInt(v)
End Function

Function GetIPDelay(f)
    v = GetINIString("machine", "IPDelay", "1000", f)
    If Not IsNumeric(v) Then v = 1000
    GetIPDelay = CInt(v)
End Function

Function DebugOutput(msg, sleepMs)
    If debugOutputFile  Then outputFileHandle.write msg & vbCrLf
    If debugOutputScreen Then wscript.echo msg
    If sleepMs > 0 Then wscript.Sleep sleepMs
End Function

Function GetINIString(Section, KeyName, Default, FileName)
    If Not FS.FileExists(FileName) Then GetINIString = Default : Exit Function
    INIContents = FS.OpenTextFile(FileName).ReadAll
    PosSection  = InStr(1, INIContents, "[" & Section & "]", vbTextCompare)
    If PosSection = 0 Then GetINIString = Default : Exit Function
    PosEnd = InStr(PosSection, INIContents, vbCrLf & "[")
    If PosEnd = 0 Then PosEnd = Len(INIContents) + 1
    sContents = Mid(INIContents, PosSection, PosEnd - PosSection)
    If InStr(1, sContents, vbCrLf & KeyName & "=", vbTextCompare) > 0 Then
        GetINIString = SeparateField(sContents, vbCrLf & KeyName & "=", vbCrLf)
    Else
        GetINIString = Default
    End If
End Function

Function SeparateField(sFrom, sStart, sEnd)
    PosB = InStr(1, sFrom, sStart, 1)
    If PosB > 0 Then
        PosB = PosB + Len(sStart)
        PosE = InStr(PosB, sFrom, sEnd, 1)
        If PosE = 0 Then PosE = Len(sFrom) + 1
        SeparateField = Mid(sFrom, PosB, PosE - PosB)
    End If
End Function
