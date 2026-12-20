# gnome-shell-extension-screenshot

Capture, annotate and pin images in GNOME Shell 50 or 51. The extension runs
inside Shell and uses its screenshot API. There is no panel icon.

## Install or upgrade

Run the installer from the repository root as your desktop user. It needs
Bash, GJS, dconf and glib-compile-schemas.

```sh
./extensions/install.sh
```

Log out and back in, then check that the state is **ACTIVE**.

```sh
gnome-extensions info screenshot@wangwindow
```

The installer enables the extension and removes the previous Cosnip extensions.
It transfers saved preferences to `/org/gnome/shell/extensions/screenshot/`
and clears the old settings. Existing values at the new path take precedence.
Custom shortcuts survive the upgrade.

## Take your first screenshot

Press **F1** and drag to select a region, or click a highlighted window.
Use **Tab** to toggle window detection. Draw an arrow on the selection,
then choose **Copy**. Press **F3** to pin the clipboard image above your windows.
Drag the pin to move it, scroll to zoom and right-click to close it.

To change shortcuts, the action for Enter, save location or pin limit, run

```sh
gnome-extensions prefs screenshot@wangwindow
```

## Automate capture

Update scripts that used the previous D-Bus name, object path or interface.
This command opens the selection overlay in the active desktop session.

```sh
gdbus call --session --dest org.screenshot.Native \
  --object-path /org/screenshot/Native --method org.screenshot.Native.Snip
```

## Test changes

With Python 3, GNOME Shell, GJS, GTK 4 and a working D-Bus installation,
run both commands from the repository root.

```sh
python3 extensions/tests/headless.py
python3 extensions/tests/headless.py --hidpi
```

The first run checks 100% and 125% scaling. The second checks 200%.
Each starts a private Shell session and checks capture pixels, annotations,
text input, pins and image export.
