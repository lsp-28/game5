@echo off
setlocal
set "GODOT_EXE=G:\Godot\Godot_v4.7.1-stable_win64.exe"
set "PROJECT_DIR=%~dp0"
"%GODOT_EXE%" --path "%PROJECT_DIR%"
