# 🔇➡️🔊 Fix Focusrite Audio

Silent one-click fix for the Focusrite Scarlett USB audio interface "no sound" bug on Windows.

## 🐛 The Problem

Focusrite Scarlett interfaces (tested with Scarlett 2i2) periodically enter a stuck state where:
- ✅ Windows shows the device as **OK** — no errors anywhere
- ✅ Driver is loaded, audio services running
- ❌ **No audio comes out**

There is **no way to detect** this stuck state from Windows — all device properties are identical whether it works or not. This is a Focusrite driver bug.

The only fix is to disable and re-enable the device in Device Manager. This tool automates that into a **silent, one-click operation** — no windows, no UAC prompts.

## 📦 Installation

### 1. Download

```powershell
git clone https://github.com/SensorsIot/Fix-Focusrite-Audio.git
```

Or download the [ZIP file](https://github.com/SensorsIot/Fix-Focusrite-Audio/archive/refs/heads/main.zip) and extract it.

### 2. Install (one-time, requires Admin)

Right-click **`Install-FocusriteFix.ps1`** → **Run with PowerShell**

> 💡 Accept the UAC prompt — this is the only time you'll see it.

This will:
- 📁 Copy scripts to `C:\Program Files\Fix-Focusrite-Audio\`
- ⏱️ Create a scheduled task `Fix-Focusrite-Audio` (runs elevated without UAC)
- 🖥️ Place a **"Fix Focusrite"** shortcut on your Desktop

## 🚀 Usage

When your Scarlett has no audio output:

**Double-click "Fix Focusrite" on your Desktop** 🖱️🖱️

That's it! No window, no UAC prompt. The device resets in ~5 seconds and audio is restored.

## 🗑️ Uninstall

Run in an **elevated PowerShell**:

```powershell
& "C:\Program Files\Fix-Focusrite-Audio\Fix-Focusrite.ps1" -Uninstall
```

This removes the scheduled task, desktop shortcut, and installed files.

## ⚙️ How It Works

1. The desktop shortcut runs `Fix-Focusrite.ps1` which triggers the scheduled task via `schtasks /run`
2. The scheduled task runs `Fix-Focusrite.ps1 -RunFix` with elevated privileges (S4U logon — no password stored, no UAC)
3. `-RunFix` auto-detects the Focusrite USB device and performs:
   - `Disable-PnpDevice` → wait 3s → `Enable-PnpDevice`

This forces the Focusrite driver to reinitialize USB audio streaming.

## 🔧 Tested With

- Focusrite Scarlett 2i2 (USB, VID 1235 / PID 8202)
- Windows 11 Pro
- Focusrite Driver v4.119.13.33

Should work with other Focusrite Scarlett models that use the same driver class (`Focusrite Audio`).

## 📄 License

MIT
