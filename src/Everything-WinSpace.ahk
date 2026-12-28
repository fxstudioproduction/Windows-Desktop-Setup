#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook

; Only Win+Space is intercepted. No keyboard logging.
#Space::{
    Run('"' EnvGet("ProgramFiles") '\Everything\Everything.exe" -no-new-window')
    KeyWait("Space")
}
