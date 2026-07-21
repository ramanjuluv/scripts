# Microsoft PowerToys for developers

PowerToys is a Windows productivity application (sometimes called
“powertools” informally), not a PowerShell module. This repo installs it only
with the optional desktop-app set:

```powershell
winget install --id Microsoft.PowerToys --source winget
.\ps\bootstrap.ps1 -IncludeDesktopApps
```

Useful modules to evaluate individually:

- PowerToys Run: application, file, command, calculation, and unit search.
- FancyZones: repeatable window layouts.
- Command Not Found: suggests Winget packages for unknown PowerShell commands.
- Environment Variables: Windows user/system variable editor.
- File Locksmith: shows processes holding a file open.
- Hosts File Editor: safer structured editing of the Windows hosts file.
- Peek: quick file preview.
- PowerRename: previewable bulk rename.
- Text Extractor: OCR text from the screen.
- Keyboard Manager: remapping; leave disabled if standard shortcuts are the goal.

Enable only modules that solve a recurring need. Export/back up PowerToys
settings separately; this repository deliberately does not impose key remaps or
window layouts. Official installation:
<https://learn.microsoft.com/windows/powertoys/install>. Module reference:
<https://learn.microsoft.com/windows/powertoys/>.
