# zen-new-window-space

Makes new windows in [Zen Browser](https://zen-browser.app/) open in the
**space you're currently in**, instead of always opening in the first
(default) space.

## The problem

Zen organizes tabs into Spaces (workspaces), each optionally tied to a
container. But when you open a new window (`Ctrl+N`), it always lands in the
first space in your list — not the one you were just using. If your muscle
memory is `Ctrl+N` → `Ctrl+L` → type URL, every new window dumps you (and
your container) into the wrong space.

This is long-standing upstream behavior with no setting to change it
(see [zen-browser/desktop#1034](https://github.com/zen-browser/desktop/issues/1034),
[#1811](https://github.com/zen-browser/desktop/issues/1811)). The root cause:
Zen's session manager never sets `activeZenSpace` when cloning state into a
brand-new window, so the workspace manager falls back to `spaces[0]`.

## What this mod does

A small [AutoConfig](https://support.mozilla.org/en-US/kb/customizing-firefox-using-autoconfig)
script that runs inside Zen. When a new browser window finishes opening, it:

1. Finds the previously focused Zen window (the one you pressed `Ctrl+N` in),
2. Reads its active space via the `gZenWorkspaces` API,
3. Waits for the new window's workspaces to initialize, then switches it to
   that space with `gZenWorkspaces.changeWorkspaceWithID()`.

Because container assignment follows the space, new tabs in the new window
open in the right container too.

It deliberately leaves alone:

- windows restored at startup (they keep their own saved space),
- private windows and popups.

Note that reopening a closed window (`Ctrl+Shift+N`) pulls it into your
current space rather than its remembered one.

Works whether or not you have window sync (`zen.window-sync.enabled`)
enabled.

## Install

### Arch Linux (zen-browser-bin from the AUR)

```sh
git clone https://github.com/bendavis78/zen-new-window-space
cd zen-new-window-space
sudo ./install.sh
```

Zen package updates replace the install directory and wipe the mod. To
re-apply it automatically after every update, install the pacman hook
instead:

```sh
sudo ./install.sh --hook
```

### Other Linux / manual install

Copy two files into Zen's install directory (the directory containing the
`zen` binary):

```sh
sudo install -m644 zen-mods.cfg "$ZEN_DIR/zen-mods.cfg"
sudo install -Dm644 zz-zen-mods-prefs.js "$ZEN_DIR/defaults/pref/zz-zen-mods-prefs.js"
```

### macOS

```sh
ZEN_DIR="/Applications/Zen Browser.app/Contents/Resources"
sudo install -m644 zen-mods.cfg "$ZEN_DIR/zen-mods.cfg"
sudo install -m644 zz-zen-mods-prefs.js "$ZEN_DIR/defaults/pref/zz-zen-mods-prefs.js"
```

(Re-apply after Zen updates here too.)

Then **fully restart Zen** (quit all windows, relaunch).

## Uninstall

```sh
sudo ./install.sh --uninstall
```

or delete `zen-mods.cfg` and `defaults/pref/zz-zen-mods-prefs.js` from the
install directory.

## Troubleshooting

If new windows still open in the first space after a full restart, open the
Browser Console (`Ctrl+Shift+J`) and look for errors mentioning
`zen-mods.cfg`.

## Caveats

- AutoConfig scripts run with full browser privileges and
  `general.config.sandbox_enabled` set to `false` — the same mechanism used
  by JS mod loaders like fx-autoconfig/Sine. Read `zen-mods.cfg` (it's ~60
  lines) before installing; that's the entire mod.
- AutoConfig is install-wide, so the mod applies to all profiles.
- If you already use another AutoConfig file (`general.config.filename`
  already set), merge the contents of `zen-mods.cfg` into it instead of
  installing this one.

## Compatibility

Verified against Zen 1.20.2b and current `main` (June 2026). The mod relies
on these `gZenWorkspaces` members: `activeWorkspace`, `promiseInitialized`,
`isPrivateWindow`, `getWorkspaceFromId()`, `changeWorkspaceWithID()`. If a
future Zen release renames them, the mod fails safely (errors are reported
to the Browser Console; windows just fall back to stock behavior).

## License

MIT
