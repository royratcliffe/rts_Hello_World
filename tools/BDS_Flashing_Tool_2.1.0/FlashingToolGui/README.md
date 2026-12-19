# BDS Flashing GUI

This F# WPF front end launches the existing `FlashingUtilities\bds_flashing_tool.exe`
with the selected `config.ini`. It keeps the utility's working directory at the
folder containing the configuration, streams its output into the window, and
requires confirmation before starting. It does not terminate the flashing
process when the window closes.

Run from the repository root with:

```powershell
dotnet run --project tools\BDS_Flashing_Tool_2.1.0\FlashingToolGui\BdsFlashingGui.fsproj
```

The GUI detects the tool folder by searching upwards from its executable
directory. The selected `config.ini` must be in the BDS flashing tool folder,
with `FlashingUtilities` alongside it.
