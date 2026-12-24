# Welcome to my dotfiles

Here are the configuration for the tooling I use daily. It includes [neovim](https://neovim.io) (code editor), [tmux](https://github.com/tmux/tmux/wiki) (terminal multiplexer), [zsh](https://www.zsh.org) (shell), [oh-my-zsh](https://ohmyz.sh) (zsh framework), [powerlevel10k](https://github.com/romkatv/powerlevel10k) (zsh theme), and [alacritty](https://alacritty.org) (terminal emulator).

## Bootstrap (Linux)

Run this on a fresh install or after distro hopping:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/zikkas/dotfiles/main/bootstrap.sh)"
```

To use a fork or test locally, set `CHEZMOI_REPO`:

```sh
CHEZMOI_REPO=https://github.com/yourname/dotfiles.git sh bootstrap.sh
```

`bootstrap.sh` installs `chezmoi` and `git` using the distro's package manager, then runs `chezmoi init --apply`, which prompts once and saves your answers in `~/.config/chezmoi/chezmoi.toml` under `[data]`:

- Git name and email
- CLI/system package groups: `cli`, `editor`, `containers`, `dev` (`core` is always installed)
- GUI apps and fonts (separate from CLI packages, none selected by default):
  `ghostty`, `caskaydia-cove` (CaskaydiaCove Nerd Font), `alacritty`
- Typesetting tools (separate class, none selected by default): `typst`, `latex`
- Extra distro package names (space-separated, optional)
- Upgrade system packages first (default: yes)
- Install oh-my-zsh, Powerlevel10k and zsh plugins (default: yes)
- Install pyenv and nvm (default: yes)
- Install uv and uv-managed tools (default: yes)
- Install Rust toolchain via rustup (default: yes; `$HOME/.cargo/bin` is added to `PATH`)
- topydo todo folder (only when uv/topydo is enabled; `~/.todo` by default, e.g. `/mnt/c/Users/you/Sync/todo` in WSL) — used by `~/.config/topydo/config`
- Set zsh as the default shell (default: no)

Supported distro families: Fedora/Nobara (`dnf`), Arch derivatives (`pacman`), Debian/Ubuntu (`apt`), openSUSE (`zypper`), Void (`xbps`), Alpine (`apk`). Ghostty uses Fedora COPR or the community `.deb` installer when the distro repo doesn't provide it; CaskaydiaCove Nerd Font is installed to `~/.local/share/fonts/CaskaydiaCove` and registered with `fc-cache`.

After the prompts, chezmoi runs the scripts in order:

1. `run_once_before_05-upgrade.sh.tmpl` — upgrade system packages (once)
2. `run_onchange_before_10-packages.sh.tmpl` — install selected CLI/system packages
3. `run_onchange_after_20-tools.sh.tmpl` — install oh-my-zsh/p10k/plugins, uv tools, Rust, pyenv/nvm, create the topydo folder, and offer `chsh`
4. `run_onchange_after_30-gui.sh.tmpl` — install selected GUI apps and fonts (skipped when none are selected)
5. `run_onchange_after_40-typesetting.sh.tmpl` — install selected typesetting tools (skipped when none are selected)

`typst` installs the native packages where available, falling back to official prebuilt binaries for `typst`, `tinymist` (LSP) and `typstyle` (formatter) in `~/.local/bin` — matching what `typst-preview.nvim` and `tinymist` expect. `latex` installs TeX Live, `latexmk`, and `zathura` + `zathura-pdf-poppler` for `vimtex` PDF preview.

To change selections later, edit the answers with `chezmoi edit-config` and run `chezmoi apply`. Changing the selected packages, GUI apps, typesetting tools or runtimes re-renders the `run_onchange` scripts so they run again; disabling an option stops future installs but does not uninstall existing tools.

To add or rename a package group, update `groups` in `.chezmoidata/packages.toml` **and** the choice list in `.chezmoi.toml.tmpl`. Per-family package names live in `packages.<family>` inside each group. GUI app definitions live in `.chezmoidata/gui.toml` and typesetting definitions in `.chezmoidata/typesetting.toml`; their choice lists also live in `.chezmoi.toml.tmpl`.

## Zsh

Z-Shell or zsh is a configurable UNIX shell that provides powerful community-backed plugins.

### Zsh Installtion

- Ubuntu/Debian

  ```bash
  sudo apt install zsh
  ```

- Arch

  ```bash
  sudo pacman -Syu zsh
  ```

### Set Zsh as Default Shell

Add the following line at the top of `.bashrc`

```bash
exec zsh
```

If you ever want to remove zsh you should delete the added line.

## Oh-My-Zsh

Oh-My-Zsh is a zsh framework that manges themes, plugins, and configuration. It is well-maintained and documented with a wide arange of pre-installed plugins.

### Oh-My-Zsh Installation

Just run the following:

```bash
curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh | sh
```

### Oh-My-Zsh Plugins

Oh-My-Zsh comes backed with a lot of useful plugins [built-in plugins](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins). I use some additional plugins as well.

Additional Plugins:

- [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use). This plugin will show you aliases you have set so that you can use them.
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions). This plugin suggest command completeion depending on your past commands usage.
- [zsh-bat](https://github.com/fdellwing/zsh-bat). This plugin will use `bat` instead of `cat` when ever `cat` is called. **`bat`** is the same as `cat` but is git and code aware. **You must install `bat` before hand**. I recommend installing it using `webi`.

  ```bash
  curl -sS https://webi.sh/bat | sh
  ```

- [zsh-lsd](https://github.com/z-shell/zsh-lsd). This plugin will use `lsd` instead of `ls` when ever `ls` is called. **`lsd`** is the same as `ls` with support for better and cleaner font and coloring. **You must install `lsd` before hand**. I recommend installing it using `webi`.

  ```bash
  curl -sS https://webi.sh/lsd | sh
  ```

- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting). This plugin provide highlighting in the terminal so you know what is a command and what is just an argument.

You will need `git` to install most of Oh-My-Zsh related configuration and plugins so I advise you to install `git` first.

To install git:

- Arch

  ```bash
  sudo pacman -Syu git
  ```

- Ubuntu/Debian

  ```bash
  sudo apt install git
  ```
