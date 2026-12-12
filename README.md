# canaryfetch

A tiny pacman status line for your shell. It shows pending updates, when you last upgraded, and any Arch news posted since then, so you see "manual intervention required" before you `-Syu`, not after.

```
72 updates pending
last upgraded: 2026-12-02 06:10:20
⚠ arch news (2d ago): "foo >= 2.0 requires manual intervention"
```

It prints from a cache in well under a millisecond (tested at around 0.5ms). When the cache is older than 2 hours, a detached background process refreshes it, so your shell never waits on the network. The first run has no data yet; run it again a few seconds later.

## Install

Arch (installs through pacman, so `sudo pacman -Rns canaryfetch` removes it):

```sh
git clone https://github.com/axshx/canaryfetch && cd canaryfetch/packaging/arch
makepkg -si
```

Nix, on an Arch system (it still uses Arch's `checkupdates` and `curl`):

```sh
nix profile install github:axshx/canaryfetch
```

The cache and your config live in `~/.cache/canaryfetch` and
`~/.config/canaryfetch`; delete those too if you're done with it.

## Run

Add it to your `.zshrc` or `.bashrc`, on its own or after fastfetch:

```sh
fastfetch; canaryfetch
```

## Config

Copy `/usr/share/doc/canaryfetch/config.example.ini` (with Nix,
`~/.nix-profile/share/doc/canaryfetch/config.example.ini`) to
`~/.config/canaryfetch/config.ini`:

```ini
[colors]
key = blue
value = none
warning = yellow
```

Colours are ANSI names (`black` `red` `green` `yellow` `blue` `magenta`
`cyan` `white`, `bright_<colour>`, or `none`), so they follow your terminal
theme. Output is plain when piped or when `NO_COLOR` is set.

## License

Copyright (c) 2026 axshx. [GPL-3.0](LICENSE).
