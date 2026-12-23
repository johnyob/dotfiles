# dotfiles

> btw I use nix

nix-darwin + home-manager

```sh
cddf
sudo darwin-rebuild switch --flake .#earth
```

## Keybindings

`System` is left ⌘ on the Glove80. Use right ⌘ or toggle apps mode with
`System+Esc` for shortcuts AeroSpace takes over.

### Chrome

[chrome.nix](modules/darwin/chrome.nix) has the defaults, shortcuts and extensions.
Local bookmark exports go in `bookmarks.local.*` (gitignored).

If the extensions change, rebuild, run `open /etc/chrome.mobileconfig`
and install the profile in System Settings. Check `chrome://policy`.

| Keys | Action |
| --- | --- |
| `System+N` | New Chrome window from anywhere |
| `System+Q` | Close this window on key release |
| `Ctrl+Shift+H/L` | Previous / next tab |
| `Ctrl+Shift+W` | Close tab |
| Right `⌘` + `Shift+L` | Collapse / expand vertical tabs |
| `⌘Shift+A` | Search tabs |
| `Ctrl+⌘P` / `Ctrl+⌘C` | New tab in a new group / current group |
| `Ctrl+⌘Z/X` | Previous / next group |
| `Ctrl+Shift+Page Up/Down` | Move tab left / right |

### Neovim

| Keys | Action |
| --- | --- |
| `Space` | Show shortcuts |
| `Ctrl+h/j/k/l` | Focus left / down / up / right |
| `Space w -` or `Space w s` | Split below |
| `Space w \|` or `Space w v` | Split right |
| `Space w H/J/K/L` | Move split left / down / up / right |
| `Space w` then arrow / `=` | Resize / equalize splits |
| `Space w w/d/o` | Previous window / close window / close others |
| `Ctrl+\` or `Space t t` | Toggle terminals |
| `2 Ctrl+\` | Toggle terminal 2 |
| `Space t n/d` | New terminal in working directory / file directory |
| `Space t h/v/f` | Toggle terminal below / right / floating |
| `Space t s/r` | Select / rename terminal |
| `Esc` / `i` | Enter / leave terminal normal mode |

### AeroSpace

MacBook `1–5`, Odyssey `6–9` and `0`. All ten work on a single display.
The mouse follows focus between displays.

| Keys | Action |
| --- | --- |
| `System+h/j/k/l` | Focus left / down / up / right |
| `System+Shift+h/j/k/l` | Move window left / down / up / right |
| `System+-` / `System+\|` | Place next window below / beside |
| `System+number` / `System+Shift+number` | Switch workspace / send window there |
| `System+Tab` | Previous workspace |
| `System+Ctrl+Tab` | Move window to next display and follow it |
| `System+Shift+Tab` | First free workspace on this display |
| `System+E` / `System+W` | Tiles / accordion |
| `System+F` / `System+Shift+Space` | Toggle fullscreen (Find in Chrome) / floating |
| `System+R` then `h/j/k/l` | Resize narrower / shorter / taller / wider |
| `Esc` or `Return` | Exit resize mode |
| `System+=` / `System+Shift+R` | Balance sizes / flatten splits |
| `System+Esc` | Toggle app shortcuts |

### Kitty

| Keys | Action |
| --- | --- |
| `System+Return` | New Kitty window on the current workspace |
| `System+Q` | Close this window |
| `Ctrl+Shift+N` / `Ctrl+Shift+W` | Open / close a pane |
| `Ctrl+Shift+T` / `Ctrl+Shift+Q` | Open / close a tab |
| `System+C` / `System+V` | Copy / paste |
