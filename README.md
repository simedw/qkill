# qkill

Missing `xkill` on macOS?

There is a stuck window, a mystery overlay, or an unresponsive dialog on your screen—but you cannot quite tell which application owns it. You reach for `xkill`, only to remember that you are on a Mac.

Fret not: `qkill` will do the job. It is a spiritual successor to `xkill` for macOS, built using Quartz Window Services. Run `qkill`, point at the offending window, and click. qkill identifies the process behind it and sends it `SIGKILL`.

Unlike X11's `xkill`, which closes a client's connection to the X server, macOS does not expose an equivalent client connection. qkill therefore terminates the process that owns the selected window directly.

## Build

```sh
swift build -c release
```

## Install

For a conventional system-wide installation:

```sh
sudo install -d /usr/local/bin
sudo install -m 755 .build/release/qkill /usr/local/bin/qkill
```

You can then run `qkill` from any terminal.

## Run

```sh
qkill
```

The cursor changes to a crosshair. Left-click a window to kill its process, right-click to print its PID without killing it, or press Escape to cancel.
The selected application's name and PID are printed before `SIGKILL` is sent.

Use `qkill --help` to display the command summary and controls without entering targeting mode.

## Important

`SIGKILL` gives the target no opportunity to save work or clean up. Use this only for applications that cannot be quit normally.

The utility can kill only processes your user account has permission to signal. It refuses to target `WindowServer`, `loginwindow`, or itself.

## License

qkill is available under the [MIT License](LICENSE).
