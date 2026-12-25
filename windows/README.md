# Sehrpad for Windows

Hold **right Ctrl** (or another key you choose) and the touchpad becomes a control panel. How to install it: [README](../README.en.md#install-on-windows).

- It does not work on top of programs run as administrator; Windows does not allow it.
- Windows' own three- and four-finger gestures stay active while the panel is open. Sehrpad needs one finger.
- Screen brightness works on the built-in display, and on external monitors that support DDC/CI.

## Build

.NET 10 SDK; the core and the designs also build and run on macOS and Linux.

```
dotnet run --project src/Check -c Release                 # tests
dotnet run --project src/Check -c Release -- --shots out  # pictures of the designs
dotnet publish src/Sehrpad -c Release -r win-x64 -o out/x64
out\x64\Sehrpad.exe --selftest out\selftest               # Windows: hooks, keys, panel, windows
```

Every push that touches this folder is built and tested by GitHub Actions. `scripts/release.sh` publishes a version for Mac and Windows together.
