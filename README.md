This repo tracks my config files across my laptop and desktop (both now running Arch + Sway).
Each directory in `~/dotfiles/` contains the entire path from `$HOME` to the relevant configuration files.
For example, if my foo terminal (foot) configuration was stored at `/home/thomas/.config/foot/foot.ini`, then this becomes `/home/thomas/dotfiles/foot/`, containing `.config/foot/foot.ini`.
These are then symlinked to their respective locations using [GNU stow](https://github.com/aspiers/stow), and this repo tracks all of `dotfiles/`.

Configuration that should only be applied to one system, or should differ between the systems, are declared in ignored files and included in various ways, depending on the context.
For example, `sway/.config/sway` contains a shared `config` file that defines my navigation keybinds and Sway behaviours; anything that both the laptop and desktop should have in common. We then have `set_profile` which must be created manually at setup (from the ignored `set_profile.example`, for convenience) that `include`s either `profiles/laptop` or `profiles/desktop`, each of which contain machine-specific configuration. 
This allows the `desktop` configuration to define, for example, a unique display resolution, font size, and different keysyms for the function row.

# Usage

On a fresh Arch install with `git` and `stow` installed:
```
git clone https://github.com/thomas-sheard/dotfiles "$HOME/dotfiles"
cd "$HOME/dotfiles"
chmod +x configure.sh && ./configure.sh
```
And then set profile and machine configurations (like font size) files in `sway/` (and probably anything that comes up with `find . -name "*.example"`).

Beware that stow will create directory symlinks if the target directory already exists (this is called folding). Sometimes this is desirable for configs with nested directories (see `themes/`), but sometimes it is not (eg. `.local/share`). I think I've handled the main culprits of this in `configure.sh` but if programs start dropping random files into the dotfiles this is probably why.

SDDM configuration should not be added to `configure.sh`, as login managers act before user login.
SDDM conf is one of my to-dos, and I think the least resistance approach is to have a redundand config file that must be manually copied to `etc/` (it's not an ideal solution but a full OS reinstall happens infrequently enough that it's fine.)

# Installation notes

## In /etc/pacman.conf 
Uncomment `Color` for coloured search results. Uncomment `[multilib] \ Include` and then `-Syu` to get the `multilib` repo.

## AUR
Install `paru` with `git clone https://aur.archlinux.org/paru.git`

## Essential packages (for me)

- `nvim`
- `stow`
- `waybar`
- `swaybg`
- `discord`
- `spotify`
- `steam` (requires vulkan driver providers; current dgpu is Radeon, igpu is Intel)
- `tree-sitter`
- `tree-sitter-cli`
- `xorg-xwayland`
- `noto-fonts`
- `noto-fonts-emoji`
- `ttf-nerd-fonts-symbols` (then run `fc-cache -fv`)
- `grim`
- `slurp`
- `wl-clipboard`
- `yazi`
- `ncdu`
- `poppler` 
- `udisks2`
- `udisks2-docs`
- `openssh`
- `pipewire`
- `pipewire-pulse`
- `wireplumber`
- `pavucontrol`
- `bluez`
- `bluez-utils`
- `syncthing`

texlive-*? (WIP)

## From the AUR:
- `tofi`
- `swaycwd`

## Other setup

For ssh keys (incomplete):
```
systemctl --user enable --now ssh-agent
```

For audio, ensure `pipewire`, `pipewire-pulse`, `wireplumber`, and `pavucontrol` are installed, then
```
systemctl --user enable pipewire.service pipewire-pulse.service wireplumber.service
```
and reboot.

For bluetooth, ensure `bluez` and `bluez-utils` are installed and then
```
sudo systemctl enable --now bluetooth
systemctl enable bluetooth.service 
```

## To-do:

- `typst` tabbing and syntax highlighting
    - would be cool to have * and _ autopair but delete the second if a space is pressed instead
    - ie `"\*"` -> `\*|\*`, `"* "` -> `"\* |`
    - such that typing `*word*` works, and so does `"* "`
    - similar for _
    - similar again for lists: automatically place another list element at the same level of indentation, but erase it and return to beginning of line if enter is pressed again
    - \a, \x etc expand to $x$, also \\- expand to `$-|$`
    - ;a, ;b etc expand to alpha, beta, ;A -> Alpha etc
