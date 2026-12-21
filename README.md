# Dotfiles

Personal configuration files managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Repository Structure

Each top-level application folder is a GNU Stow package whose internal hierarchy mirrors `$HOME` (for example, `nvim/.config/nvim` symlinks to `~/.config/nvim`):

```text
.
├── README.md
├── LICENSE
├── .luarc.json
└── nvim/                  # Stow package -> ~/.config/nvim
    ├── README.md          # App-specific docs (ignored by Stow by default)
    └── .config/
        └── nvim/
# Future packages follow the same pattern, e.g.:
# └── zsh/                 # Stow package -> ~/.zshrc
#     ├── README.md
#     └── .zshrc
```

> **Note on per-package `README.md` files:** GNU Stow's built-in default ignore list skips `^/README.*` at the root of each package directory, so `nvim/README.md` (and any future `<app>/README.md`) will not be symlinked into `~/README.md`. If you ever add a custom `.stow-local-ignore` or `~/.stow-global-ignore`, keep `^/README.*` in it because custom ignore files override Stow's built-in defaults.

## Packages

| Package | Description | Target Path |
| --- | --- | --- |
| [`nvim`](./nvim/README.md) | Neovim configuration (`lazy.nvim`, LSP, DAP, Treesitter, Telescope, Neo-tree) | `~/.config/nvim` |

See each package's `README.md` for app-specific prerequisites, install steps, and configuration notes.

## Prerequisites

Install **Git** and **GNU Stow** before applying any package:

### macOS (Homebrew)

```bash
brew install git stow
```

### Ubuntu / Debian (`apt`)

```bash
sudo apt update
sudo apt install -y git stow
```

### Arch Linux (`pacman`)

```bash
sudo pacman -S --needed git stow
```

### Fedora (`dnf`)

```bash
sudo dnf install -y git stow
```

> Each package may require additional tools (for example, Neovim, `ripgrep`, and a Nerd Font for `nvim`). Check the package's own README—such as [`nvim/README.md`](./nvim/README.md)—before using it.

## Usage

### 1. Clone the Repository

Clone the repository to any directory you prefer:

```bash
git clone https://github.com/murilo-antas/dotfiles.git /path/to/dotfiles
cd /path/to/dotfiles
```

### 2. (Optional) Back Up Existing Configurations

GNU Stow refuses to overwrite existing files or directories to prevent accidental data loss. If you already have a configuration for an app you want to stow, back it up first:

```bash
# Example for XDG configs (~/.config/<app>)
mv ~/.config/<app> ~/.config/<app>.bak

# Example for home-directory dotfiles (~/.<rcfile>)
mv ~/.<rcfile> ~/.<rcfile>.bak
```

### 3. Apply Symlinks with GNU Stow

> **Why `-t ~` (`--target="$HOME"`) is required:** By default, GNU Stow targets the **parent directory (`..`)** of your current working directory. Unless you clone this repository directly into `~/dotfiles`, running `stow nvim` without `--target` will create symlinks in the wrong parent directory. Always pass `-t ~` (or `--target="$HOME"`), and stow individual package folders rather than `.`.

Preview what Stow will link with a dry run first:

```bash
stow -n -v -t ~ nvim
```

Stow a single package:

```bash
stow -t ~ nvim
```

Or stow multiple packages at once (as you add more apps):

```bash
stow -t ~ nvim zsh
```

## Common Stow Commands

Run all commands from the root of the repository:

```bash
# Dry run (simulate without making changes)
stow -n -v -t ~ <package>

# Stow (create symlinks)
stow -t ~ <package>

# Restow (prune obsolete links and re-link after pulling updates)
stow -R -t ~ <package>

# Unstow (remove symlinks)
stow -D -t ~ <package>
```

> **Caution with `--adopt`:** Running `stow --adopt -t ~ <package>` moves existing conflicting files from `$HOME` into this repository and replaces them with symlinks. Only use it if you intend to review or discard the resulting changes with `git diff` / `git checkout -- .`.

## Adding a New Package

When adding configuration for another application (for example, `zsh`):

1. Create a top-level package folder mirroring paths relative to `$HOME`, along with its own `README.md`:
   ```text
   zsh/
   ├── README.md
   └── .zshrc
   ```
2. Add a row for the package to the [Packages](#packages) table above.
3. Stow it from the repository root:
   ```bash
   stow -t ~ zsh
   ```

## License

This repository is licensed under the MIT License. See [`LICENSE`](./LICENSE) for details.
