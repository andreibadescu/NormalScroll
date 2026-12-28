<p align="center"><img src="docs/icon.png" width="128" alt="NormalScroll icon"></p>

# NormalScroll

macOS uses one scroll direction for every device. "Natural" scrolling feels
right on a trackpad, but it scrolls a mouse wheel backwards.

NormalScroll reverses only the mouse wheel. Your trackpad keeps natural
scrolling and your mouse scrolls the traditional way. It is a single Swift file
of about 80 lines (plus `icon.swift`, which draws the icon), with no
dependencies and no settings.

Requires a Mac with Apple Silicon and macOS 13 or later.
Website: https://andreibadescu.github.io/NormalScroll/

## Install

1. Download [`NormalScroll.dmg`](https://github.com/andreibadescu/NormalScroll/releases/latest/download/NormalScroll.dmg),
   open it and drag NormalScroll to Applications.
2. The app is not notarized, so macOS blocks it the first time you open it. Allow it in
   **System Settings → Privacy & Security → Open Anyway**, or run:
   ```sh
   xattr -dr com.apple.quarantine /Applications/NormalScroll.app
   ```
3. Open it, then allow it in **System Settings → Privacy & Security**. The
   app needs this permission to change scroll events, and starts working as soon
   as you allow it.
   - **macOS 27.3 and later:** open **System & App Protection Override**, click
     **+**, pick NormalScroll (under Recently Requested, or from `/Applications`)
     and choose **Override System Protections**. **Choose Apps** isn't enough,
     because macOS then stops sending scroll events to the app. The page called
     Accessibility only lists assistive apps approved by Apple, so NormalScroll
     can't appear there.
   - **macOS 27.0 to 27.2:** turn on NormalScroll under **Device Control and Data
     Access**.
   - **macOS 13 to 26:** turn on NormalScroll under **Accessibility**.

   macOS has no narrower permission that lets an app change scroll events. To
   keep that power small, NormalScroll asks only for scroll events and runs in
   the App Sandbox with no network access and no access to your files. You can
   check this with `codesign -d --entitlements - /Applications/NormalScroll.app`.

A mouse icon appears in the menu bar. Its menu shows **Reversing Mouse Scroll**
when it works, or **Allow Access in System Settings…** to open the setting if the
permission is missing. Use it to turn on **Launch at Login** or to quit.

## Build from source

You need the Xcode command line tools (`xcode-select --install`).

```sh
make        # builds build/NormalScroll.app (Apple Silicon, ad-hoc signed)
make run    # builds and opens it
make dmg    # builds build/NormalScroll.dmg
```

To regenerate the icon after editing `icon.swift`, run `swift icon.swift`.

## Release

Update `CFBundleShortVersionString` in `Info.plist`, commit, then push a tag:

```sh
git tag -s v1.0.1 -m v1.0.1 && git push --tags
```

The release workflow builds `NormalScroll.dmg` on GitHub Actions and attaches
it to a new GitHub release.

## How it works

An event tap catches every scroll event. Mouse wheels send stepped scroll
events, while trackpads and the Magic Mouse send smooth ones. NormalScroll
flips the direction of the stepped events only, both vertical and horizontal, and
leaves smooth ones alone. Nothing is logged, stored or sent anywhere.

- The direction is always the opposite of the trackpad. If you turn off natural
  scrolling, the mouse scrolls the natural way.
- Some mouse drivers send smooth events, for example Logitech Options+ with
  smooth scrolling turned on. NormalScroll can't tell those apart from a
  trackpad, so it leaves them alone. Turn smooth scrolling off in the driver.
- On macOS 27.3, Input Monitoring only lets an app read events, and Choose
  Apps doesn't deliver them. macOS has no per-device scroll setting, so
  Override System Protections is the only way to reverse just the mouse.

## Troubleshooting

- **The mouse still scrolls the wrong way.** Open the menu bar icon. If it
  shows **Allow Access in System Settings…**, the permission is missing; see
  step 3 of Install.
- **The menu says Reversing Mouse Scroll, but nothing changes.** On macOS
  27.3, check that NormalScroll has **Override System Protections**, not
  **Choose Apps**. Remove it with **−** and add it again to change this.
- **It stopped working after an update or rebuild.** The app isn't signed with
  an Apple Developer ID, so macOS treats each new build as a new app. Remove
  NormalScroll from the permission list and add it again.
- **The trackpad got reversed too, or the mouse didn't.** NormalScroll judges
  each scroll event, not each device: see How it works above.

## Uninstall

Quit it from the menu bar, delete the app and remove it from the permission
list.

## License

[MIT](LICENSE)
