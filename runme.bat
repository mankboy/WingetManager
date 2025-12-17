@echo off
:: WingetManager Launcher v2.1.0
:: Written by Simon Andrews simon@sacomm.ch
:: Run WingetManager as Administrator with hidden console window
:: This batch file launches PowerShell with elevated privileges

powershell -WindowStyle Hidden -Command "Start-Process powershell -ArgumentList '-WindowStyle Hidden -ExecutionPolicy Bypass -File \"%~dp0WingetManager.ps1\"' -Verb RunAs"
