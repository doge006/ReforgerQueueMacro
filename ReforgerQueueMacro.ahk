#Requires AutoHotkey v2.0
#SingleInstance Force
#MaxThreadsPerHotkey 2

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
CoordMode "ToolTip", "Screen"

configFile := A_ScriptDir "\config.ini"
running := false

if A_Args.Length && A_Args[1] = "--check"
    ExitApp

F6::CaptureJoinButton()
F7::CaptureCancelButton()
F8::CaptureMarker("Full", "Full Server")
F9::ToggleMacro()

CaptureJoinButton() {
    global configFile, running
    if running
        return

    MouseGetPos &x, &y, &windowId
    processName := WinGetProcessName("ahk_id " windowId)
    IniWrite x, configFile, "Join", "X"
    IniWrite y, configFile, "Join", "Y"
    IniWrite processName, configFile, "Join", "Process"
    Notice("Join saved for " processName ": " x ", " y)
}

CaptureCancelButton() {
    global configFile, running
    if running
        return

    MouseGetPos &x, &y
    IniWrite x, configFile, "Cancel", "X"
    IniWrite y, configFile, "Cancel", "Y"
    Notice("Cancel button saved: " x ", " y)
}

CaptureMarker(section, label) {
    global configFile, running
    if running
        return

    MouseGetPos &x, &y
    color := PixelGetColor(x, y)
    IniWrite x, configFile, section, "X"
    IniWrite y, configFile, section, "Y"
    IniWrite Format("0x{:06X}", color), configFile, section, "Color"
    Notice(label " marker saved: " Format("0x{:06X}", color))
}

ToggleMacro() {
    global running
    if running {
        StopMacro("Stopped")
        return
    }
    RunMacro()
}

RunMacro() {
    global configFile, running

    joinX := ReadConfig("Join", "X")
    joinY := ReadConfig("Join", "Y")
    processName := ReadConfig("Join", "Process")
    cancelX := ReadConfig("Cancel", "X")
    cancelY := ReadConfig("Cancel", "Y")
    fullX := ReadConfig("Full", "X")
    fullY := ReadConfig("Full", "Y")
    fullColor := ReadConfig("Full", "Color")
    if !joinX || !joinY || !processName || !cancelX || !cancelY || !fullX || !fullY || !fullColor {
        MsgBox "Calibration missing.`n`nF6: hover Join button`nF7: hover Cancel button`nF8: hover red Full Server text"
        return
    }

    variation := Integer(ReadConfig("Detection", "Variation", 30))
    radius := Integer(ReadConfig("Detection", "Radius", 45))
    responseMs := Integer(ReadConfig("Timing", "ResponseMs", 1500))
    timeoutMs := Integer(ReadConfig("Timing", "TimeoutMs", 5000))
    retryMs := Integer(ReadConfig("Timing", "RetryMs", 1000))

    running := true
    Notice("Running - F9 stops")

    while running {
        if !WinActive("ahk_exe " processName) {
            StopMacro(processName " not focused - stopped")
            return
        }
        ReliableClick(joinX, joinY)
        Sleep responseMs
        deadline := A_TickCount + timeoutMs

        while running && A_TickCount < deadline {
            if MarkerFound(fullX, fullY, fullColor, radius, variation) {
                ReliableClick(cancelX, cancelY)
                Sleep retryMs
                break
            }
            Sleep 100
        }

        if running && A_TickCount >= deadline {
            StopMacro("No Full Server marker detected")
            SoundBeep 1000, 180
        }
    }
}

MarkerFound(x, y, color, radius, variation) {
    left := Max(0, x - radius)
    top := Max(0, y - radius)
    right := Min(A_ScreenWidth - 1, x + radius)
    bottom := Min(A_ScreenHeight - 1, y + radius)
    return PixelSearch(&foundX, &foundY, left, top, right, bottom, color, variation)
}

ReliableClick(x, y) {
    MouseMove x, y
    Sleep 50
    Click "Down"
    Sleep 150
    Click "Up"
}

ReadConfig(section, key, fallback := "") {
    global configFile
    return IniRead(configFile, section, key, fallback)
}

StopMacro(message) {
    global running
    running := false
    Notice(message)
}

Notice(message) {
    ToolTip message, 20, 20
    SetTimer () => ToolTip(), -2500
}
