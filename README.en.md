<h1 align="center">Pinesoot 松烟</h1>

<p align="center">A low-glare terminal color scheme for long sessions: neutral ground, clearly distinct colors.</p>
<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

![Pinesoot Ink preview](assets/preview-ink.svg)
![Pinesoot Paper preview](assets/preview-paper.svg)

Pinesoot (松烟, *sōngyān*) is the soot of burnt pine, used to make traditional Chinese ink. The ground is ink, the yellow is resin, the green is pine needles.

- **Ink**: dark
- **Paper**: light

## Quick start

Linux, macOS and WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.sh | sh -s -- -e
```

This detects installed programs, backs up your files, then installs and enables the themes. Without `-e` it asks before enabling. On WSL, add `--windows` to set up Windows Terminal as well. Run the same command again to update; replace `-e` with `-u` to uninstall and restore, or with `-n` to preview.

On Windows without WSL, run this in PowerShell:

```powershell
irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1 | iex
```

To uninstall: `& ([scriptblock]::Create((irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1))) -Uninstall`

## Install from a clone

Clone this repository, then run from its root:

```bash
./install.sh -e          # detect installed programs, install themes and enable them
./install.sh -n          # preview, write nothing
./install.sh             # copy theme files only
./install.sh zsh warp    # specific targets
./install.sh -s          # status
./install.sh -u          # uninstall and restore; "-u tmux" for one target
./install.sh -e --paper  # switch to the light flavor; --ink switches back
```

To update, run `git pull && ./install.sh`. Enabled programs are updated and keep their flavor.

For Windows Terminal, and for Warp, Alacritty, WezTerm and PowerShell on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`install.ps1` also accepts `-WhatIf`, `-Status` and `-Uninstall`.

By default only theme files are copied. With `-e`, `install.sh` adds a few marked lines to your config files. Anything it replaces or edits is backed up first, and uninstalling restores the original files, removes the marked lines and keeps edits you made afterwards. On WSL, `./install.sh -e --windows` covers both sides: the shell inside WSL, and Windows Terminal through `install.ps1`.

## Supported programs

- **Terminals**: Windows Terminal, Warp, Alacritty, Kitty, WezTerm, Ghostty, foot, iTerm2, Konsole, Xfce Terminal, GNOME Terminal, Ptyxis, Tilix, Terminator, Rio, Termux, VS Code, PuTTY, Xresources
- **Shells**: zsh, oh-my-zsh, fish, bash, Nushell, PowerShell, Starship
- **Tools**: ls, tree, eza, fzf, bat, delta, tmux, Vim, Neovim, lazygit, btop, Zellij, Codex, Claude Code, Antigravity CLI (1.6.1+), plus a [prompt](agents/antigravity/app-prompt.md) that generates a theme for the Antigravity app

Not every port has been run in its program yet. The [Chinese README](README.md#支持的程序) lists how each one was checked.

The repository root contains `pinesoot.plugin.zsh`, so oh-my-zsh, zinit and antidote can load it as a plugin. For Powerlevel10k, run `p10k configure` and choose **8 colors**.

## Design

- Colors are defined once, in the terminal. Shells and most tools refer only to the 16 ANSI slots, so they follow the terminal when you switch flavors. Tools with their own colors (delta, Vim, btop, lazygit, Zellij and the AI assistants) need their own switch.
- Tests keep body text between 7:1 and 13:1 contrast, colored text at 4.5:1 or more, and the six base colors perceptually distinct from each other and from body text.
- There is no purple: the `magenta` slot is orange.

See [`docs/palette.md`](docs/palette.md) for all values.

## Development

Every theme file is generated from [`palette.json`](palette.json) with Node.js 18+ and no dependencies: `npm run build`, then `npm test`. While adjusting colors, `npm run tweak` applies `palette.json` to the current terminal every time you save it.

## License

[MIT](LICENSE). See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
