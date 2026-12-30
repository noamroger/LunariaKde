# Installer modules

`install.sh` and `uninstall.sh` only run the steps. Each part of the theme has
one file here, `NN-name.sh`, loaded in the order of the numbers. Adding a file
is enough: no list to update anywhere.

## Functions

The prefix is the file name without its number, with `_` for `-`:
`30-app-style.sh` defines `app_style_files`, `app_style_apply`... All are
optional except `_remove`.

| Function | When | For |
|---|---|---|
| `x_recall` | before the options are read | set your remembered variables from what is installed (rarely needed) |
| `x_fetch` | before the backup | downloads (check `can_download` first) |
| `x_files` | after the backup | copy files to the user's folders |
| `x_apply` | after the global theme is applied | settings |
| `x_finish` | at the very end | caches, steps that need every file in place |
| `x_remove` | `uninstall.sh`, after the backup is restored, last module first | delete the files, put settings back |

At the top of the file, outside the functions, declare what the module needs:

```bash
packages apt some-package            # also: dnf, pacman, zypper
config_files gtk-3.0 gtk-4.0         # in ~/.config: backed up, then restored
add_flag --no-thing THING 0 "help"   # sets THING=0 (set THING=1 above it)
remember THING                       # the next updates keep it; also adds --thing
add_option --size SIZE 10 PIXELS "help"   # --size 12 or --size=12
```

`lib.sh` has the helpers: `by_variant LIGHT DARK`, `k` (kwriteconfig6), `kread`,
`copy_dirs`, `plasma_script`, `shell_overlay`, `in_backup`, `say`, `warn`.
Shared variables: `HERE`, `DATA`, `CONF`, `TMP`, `VARIANT`, `UPGRADE`, `KEEP`, `BACKUP`,
and from the modules `LNF`, `UI_FONT`, `CURSOR`, `ICONS`, `CLOCK_STYLE`.

## Choices of the user

An update must not undo them. `remember VARIABLE` is enough for an on/off option.
Other choices go in `~/.config/lunariarc` (group `Look`), written by
`settings/lunaria-settings.sh` and read back by your module. For a setting that
System Settings can change as well, look at the current value before the global
theme is applied (it resets it): see `41-switcher.sh` and `48-widgets.sh`.
`KEEP` is 0 when `--defaults` asks for a fresh start.

## Rules

- The scripts run with `set -euo pipefail`. Never end a function with
  `test && command`: a false test would stop the installation. Use `if`.
- Files are shared by every module: prefix your helper functions and variables.
- `uninstall.sh` restores the newest backup made before Lunaria. It may be older
  than your module and lack your files: in `x_remove`, when `in_backup FILE` is
  false, reset the keys you set, after checking that they still hold your value.
- `x_remove` must work when the module was never installed.
- Do not write to a `kwinrc` / `kdeglobals` key that another module sets.

## Plasma's shell package

The lock screen, the panel window and the widget explorer belong to a system
package. Put your version in `shell/contents/...`, laid out like
`/usr/share/plasma/shells/org.kde.plasma.desktop/contents/`:

- `File.qml` replaces the stock file;
- `File.qml.sed` patches it (preferred: it survives Plasma updates better).

`shell/lunaria-shell.sh` rebuilds a copy of the package with them at each login.
