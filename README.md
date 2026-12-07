# Turn Off Screen

Turn Off Screen is a menu bar app for Apple silicon MacBooks running macOS 13 or later. It switches off the built-in display and leaves the external desktop available while the MacBook lid is open.

## Build on your MacBook

Copy this folder to your Mac. If you need Apple's Command Line Tools, run `xcode-select --install` and finish the installation. [Apple's installation instructions](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools)

In Terminal, from inside the project folder, run

```bash
bash build.sh
open "build/Turn Off Screen.app"
```

You can also open the app from Finder or copy it to Applications. The build applies an ad-hoc signature for local use.

## Use the app

1. Connect your monitor. In **System Settings → Displays**, use an extended desktop.
2. Click the laptop icon in the menu bar and select **Turn Off Built-in Display**.
3. Select **Turn On Built-in Display** from the menu to restore the panel manually. The app also requests restoration when the last extended monitor disconnects or when you quit.

**Turn Off Automatically** is off initially. Enable it to switch off the built-in panel when an extended monitor is available. If you manually turn the built-in panel back on, the app waits for the next external monitor connection before switching it off again.

The display switch uses macOS's private SkyLight API, so behavior can vary by macOS version. Try the manual off/on and unplug steps on your Mac before enabling automatic mode. If the panel stays dark, reconnect the external monitor and select **Turn On Built-in Display**, or quit the app. Closing and reopening the lid or restarting macOS can also recover the screen. [SkyLight display switching on Apple silicon](https://github.com/calvincchan/displaytoggle)
