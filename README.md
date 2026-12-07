# Turn Off Screen

Turn Off Screen is a menu bar app for Apple silicon MacBooks running macOS 13 or later. It switches off the built-in display and leaves the external desktop available while the MacBook lid is open.

## Build on your MacBook

Unzip the project on your Mac. If you need Apple's Command Line Tools, run `xcode-select --install` in Terminal and finish the installation. [Apple's installation instructions](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools)

In Terminal, from inside the project folder, run

```bash
/bin/bash Launch.command
```

You can also open the app from Finder or copy it to Applications. The build applies an ad-hoc signature for local use.

## Use the app

1. Connect your monitor. In **System Settings → Displays**, use an extended desktop.
2. Select **Turn Off Built-in Display** in the control window or from the laptop icon in the menu bar.
3. Select **Turn On Built-in Display** to restore the panel manually. The app also requests restoration when the last extended monitor disconnects or when you quit.

If you close the control window, choose **Show Controls** from the menu bar icon or open the app again from Finder.

**Turn Off Automatically** is off initially. Enable it to switch off the built-in panel when an extended monitor is available. If you manually turn the built-in panel back on, the app waits for the next external monitor connection before switching it off again.

The display switch uses macOS's private SkyLight API, so behavior can vary by macOS version. Try the manual off/on and unplug steps on your Mac before enabling automatic mode. If the panel stays dark, reconnect the external monitor and select **Turn On Built-in Display**, or quit the app. Closing and reopening the lid or restarting macOS can also recover the screen. [SkyLight display switching on Apple silicon](https://github.com/calvincchan/displaytoggle)
