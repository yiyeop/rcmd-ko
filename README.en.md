# rcmd-ko

[한국어](README.md) | **English**

A CLI that turns **Right Command → Korean/English input switch** on and off, using only built-in macOS tools.

## Install

### 1. Get it

**git clone** (easy to update)

```bash
git clone https://github.com/yiyeop/rcmd-ko.git ~/.rcmd-ko
mkdir -p ~/.local/bin
ln -sf ~/.rcmd-ko/rcmd-ko ~/.local/bin/rcmd-ko
```

Update: `git -C ~/.rcmd-ko pull`

**Script only**

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/yiyeop/rcmd-ko/main/rcmd-ko -o ~/.local/bin/rcmd-ko
chmod +x ~/.local/bin/rcmd-ko
```

### 2. Add to PATH

`~/.local/bin` is not on the default macOS `PATH`. If it isn't on yours yet, add it to your shell config.

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

### 3. First-time setup

If you were using Karabiner-Elements, quit it first (both grabbing the keyboard at once conflicts).

```bash
rcmd-ko setup     # register the shortcut + on
rcmd-ko status    # check
```

## Usage

| Command | Description |
|---|---|
| `rcmd-ko setup` | Register the shortcut + on (run once) |
| `rcmd-ko on` / `off` | Turn the remap on/off; persists across reboots |
| `rcmd-ko toggle` | Switch between on and off |
| `rcmd-ko status` | Remap, persistence, shortcut and Karabiner state |
| `rcmd-ko shortcut set` | Bind shortcut 61 to F18 (the original value is backed up once to `~/.config/rcmd-ko/`) |
| `rcmd-ko shortcut restore` | Restore the shortcut to its original value |

The CLI's output messages are in Korean.

## Caveats

- `hidutil property --set UserKeyMapping` **replaces the whole mapping list**. Any other `hidutil` mappings you use will be removed too.
- Applying the shortcut immediately relies on the private tool `activateSettings -u`. If it doesn't take effect, log out and back in.
- The remap applies to every keyboard. To limit it to one keyboard you'd need `hidutil property --matching '{"VendorID":..,"ProductID":..}'` (not implemented).

## Troubleshooting

### `rcmd-ko: command not found`

Almost always `~/.local/bin` is not on your `PATH` (it isn't by default on macOS).

1. Find the cause

   ```bash
   ls -l ~/.local/bin/rcmd-ko                          # does the link exist?
   echo $PATH | tr ':' '\n' | grep -n local/bin        # is it on PATH?
   ```

   If the first line shows `-> .../.rcmd-ko/rcmd-ko` but the second command prints nothing, it's a `PATH` problem.

2. Add it to `PATH`

   ```bash
   echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
   rcmd-ko status
   ```

3. Still not working

   - No link (`No such file or directory`): create it again.

     ```bash
     ln -sf ~/.rcmd-ko/rcmd-ko ~/.local/bin/rcmd-ko
     ```

   - The link exists but won't run: check that `ls -l ~/.rcmd-ko/rcmd-ko` shows the execute bit (`x`); if not, run `chmod +x ~/.rcmd-ko/rcmd-ko`.
   - With Homebrew, you can skip `PATH` changes and link into a folder already on it.

     ```bash
     ln -sf ~/.rcmd-ko/rcmd-ko "$(brew --prefix)/bin/rcmd-ko"
     ```

### Right ⌘ doesn't switch the input source

- If `rcmd-ko status` shows `karabiner: 실행 중` (running), quit Karabiner-Elements. While Karabiner holds the keyboard, the `hidutil` mapping is ignored.
- If it shows `shortcut: 미설정` (not set), run `rcmd-ko shortcut set`.
- If the shortcut is bound to F18 and it still does nothing, log out and back in (applying the shortcut immediately failed).

## Fully uninstalling Karabiner-Elements (optional)

Quitting it is enough, but if you want to remove the app, its virtual keyboard driver and its settings entirely, use [`scripts/uninstall-karabiner.sh`](scripts/uninstall-karabiner.sh).

```bash
# if you cloned the repo
bash ~/.rcmd-ko/scripts/uninstall-karabiner.sh

# if you didn't: download it, read it, then run it
curl -fsSL https://raw.githubusercontent.com/yiyeop/rcmd-ko/main/scripts/uninstall-karabiner.sh -o uninstall-karabiner.sh
less uninstall-karabiner.sh
bash uninstall-karabiner.sh
```

- Requires `sudo`. It deactivates the system extension, removes LaunchDaemons/Agents, deletes the apps, caches and logs, and forgets the `pkgutil` receipts.
- **It also deletes `~/.config/karabiner` (your settings).** Back it up first if you might use it again.

  ```bash
  cp -R ~/.config/karabiner ~/karabiner-backup
  ```

- Reboot when it's done, then check with `rcmd-ko status` that the mapping is still active.

## How it works

1. `hidutil` remaps Right Command (HID `0xE7`) to F18 (`0x6D`). It's handled at the kernel level, so nothing stays running in the background.
2. The system shortcut "Select next source in Input menu" (symbolic hotkey `61`) is bound to F18.
3. `hidutil` mappings are lost on reboot, so `on` also installs a LaunchAgent (`~/Library/LaunchAgents/com.local.rcmd-ko.plist`) and `off` removes it.

## Testing

You can check the shortcut logic without touching your real settings by pointing it at another domain through env vars.

```bash
RCMD_KO_HOTKEY_DOMAIN=com.local.rcmd-ko.test XDG_CONFIG_HOME=/tmp/rcmd-ko-cfg ./rcmd-ko shortcut set
```
