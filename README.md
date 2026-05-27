# Screen Mirror Widget

Screen Mirror Widget is a small Plasma 6 widget for launching
[`scrcpy`](https://github.com/Genymobile/scrcpy) against connected Android
devices.

It reads `adb devices -l`, shows each available device by model name, and starts
`scrcpy` with the correct device serial when you choose one from the widget
popup. Devices with multiple Android displays are shown once per display.

## Features

- Plasma panel or system tray style widget
- Automatic refresh of connected ADB devices
- Device list labeled by Android model name
- Multi-display device entries with the target Android display ID
- One-click `scrcpy` launch per device
- Optional fullscreen launch
- Optional launch with the Android device screen turned off
- No stored device history or configuration

## Requirements

- Plasma 6
- `adb` from Android platform tools
- `scrcpy`
- Python 3

## Install

Clone the repository, then run:

```bash
./install.sh
```

After installation, add **Screen Mirror Widget** from Plasma's widget picker.

If Plasma does not show the widget immediately, restart Plasma Shell or log out
and back in.

## Usage

1. Connect or pair an Android device with ADB.
2. Open the widget popup.
3. Select a device action:
   - start normally
   - start fullscreen
   - start and turn the device screen off

The normal launch command is equivalent to:

```bash
scrcpy -s DEVICE_SERIAL
```

For multi-display devices, the widget launches the selected display with:

```bash
scrcpy -s DEVICE_SERIAL --display-id DISPLAY_ID
```

For wireless ADB devices, the serial usually looks like `192.0.2.10:5555`. For
USB devices, it is typically a device-specific serial string.

## Development

Run the helper directly:

```bash
contents/scripts/screen-mirror-helper list
contents/scripts/screen-mirror-helper launch DEVICE_SERIAL
contents/scripts/screen-mirror-helper self-test
```

Run basic checks:

```bash
qmllint contents/ui/main.qml contents/ui/FullRepresentation.qml contents/ui/CompactRepresentation.qml
python3 -m py_compile contents/scripts/screen-mirror-helper
```

Install or upgrade the local widget package:

```bash
./install.sh
```

## Package ID

```text
io.github.itonia149.screen-mirror-widget
```

## License

MIT
