# Neovim Configuration

Personal Neovim configuration stowed to `~/.config/nvim`. See the [root README](../README.md) for general GNU Stow instructions.

## Requirements

### Core Dependencies

- **Neovim `>= 0.11`** — required for the native `vim.lsp.config` / `vim.lsp.enable` API used in `lua/plugins/lsp-config.lua`.
- **Git** — bootstraps `lazy.nvim` and installs plugins.
- **ripgrep (`rg`)** — required for Telescope `live_grep` (`<leader>fg`).
- **C compiler (`gcc` or `clang`), `make`, `curl`, `tar`, `unzip`, `tree-sitter-cli`** — required to compile `nvim-treesitter` (`main` branch) parsers and download `mason.nvim` packages. (`tree-sitter-cli` can also be installed via `:MasonInstall tree-sitter-cli`.)
- **[Nerd Font](https://www.nerdfonts.com/)** — required in your terminal for file/UI icons (`mini.icons`, `neo-tree.nvim`, `lualine.nvim`, `bufferline.nvim`).

### Optional / Recommended Dependencies

- **`fd` (`fd-find` on Debian/Ubuntu)** — faster file search in Telescope.
- **ImageMagick** (plus a graphics-capable terminal such as Kitty, Ghostty, or WezTerm) — enables `3rd/image.nvim` previews in Neo-tree.

> **Note:** A system `lua` package is **not** required. Neovim bundles its own LuaJIT runtime, and `lazy.nvim` manages any LuaRocks requirements automatically via `hererocks`.

### Install Examples

#### macOS (Homebrew)

```bash
# Required (Xcode Command Line Tools provides clang/make: xcode-select --install)
brew install neovim git ripgrep tree-sitter-cli

# Recommended / Optional
brew install fd imagemagick
brew install --cask font-jetbrains-mono-nerd-font
```

#### Ubuntu / Debian (`apt`)

```bash
sudo apt update
sudo apt install -y git ripgrep fd-find build-essential curl unzip tar

# Optional (image previews)
sudo apt install -y imagemagick
```

> **Neovim version note:** Many Debian/Ubuntu `apt` repositories ship Neovim `< 0.11`. Install Neovim `>= 0.11` from the [official Neovim releases](https://github.com/neovim/neovim/releases), Homebrew, or an up-to-date PPA.

#### Arch Linux (`pacman`)

```bash
sudo pacman -S --needed neovim git ripgrep fd base-devel curl unzip tar tree-sitter-cli

# Optional (image previews & Nerd Font)
sudo pacman -S --needed imagemagick ttf-jetbrains-mono-nerd
```

#### Fedora (`dnf`)

```bash
sudo dnf install -y neovim git ripgrep fd-find gcc make curl unzip tar

# Optional (image previews)
sudo dnf install -y ImageMagick
```

## Language Tooling (LSP, DAP, Formatters & Linters)

- **Automatically installed via Mason:**
  - `lua_ls` (via `mason-lspconfig.nvim`)
  - `coreclr` / `netcoredbg` (via `mason-nvim-dap.nvim`)
- **Additional tools configured** in `lsp-config.lua` and `none-ls.lua` (install via `:Mason` or your language toolchain for the languages you use):
  - **Lua:** `stylua`
  - **C# / .NET:** `.NET SDK`, `omnisharp` (`:Mason`), `csharpier`
  - **Go:** `go` (`gofmt`), `golangci-lint`
  - **JavaScript / TypeScript:** `node` / `npm`, `prettier`

## Installation & First Launch

### 1. (Optional) Back Up Your Existing Neovim Config

Before creating symlinks, back up any existing Neovim configuration:

```bash
mv ~/.config/nvim ~/.config/nvim.bak
```

If you also want a completely clean plugin/state slate, you can optionally back up Neovim's data, state, and cache directories:

```bash
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

### 2. Stow the `nvim` Package

From the root of the dotfiles repository:

```bash
cd /path/to/dotfiles
stow -t ~ nvim
```

### 3. First Launch

Start Neovim:

```bash
nvim
```

On the first launch:

- `lazy.nvim` automatically clones itself and installs all plugins locked in `lazy-lock.json`.
- `mason-lspconfig` and `mason-nvim-dap` install `lua_ls` and `coreclr`.
- `nvim-treesitter` compiles parsers (`:TSUpdate`).

Run `:checkhealth` inside Neovim to confirm all required tools and plugins are healthy.

## Included Plugins & Keymaps Overview

- **Plugin manager:** `lazy.nvim`
- **Theme & UI:** `catppuccin`, `lualine.nvim`, `bufferline.nvim`, `mini.icons`, `snacks.nvim`, `neo-tree.nvim`
- **Search & Syntax:** `telescope.nvim`, `telescope-ui-select.nvim`, `nvim-treesitter`
- **LSP, Completion & Formatting:** `mason.nvim`, `mason-lspconfig.nvim`, `nvim-lspconfig`, `none-ls.nvim`, `nvim-cmp`, `LuaSnip`
- **Debugging:** `nvim-dap`, `nvim-dap-ui`, `mason-nvim-dap.nvim`

**Leader key:** `<Space>` · **Local leader:** `\`

| Category | Keymap | Action |
| --- | --- | --- |
| **Windows** | `<C-h/j/k/l>` | Move between splits |
| **Buffers** | `<S-h>` / `<S-l>`, `[b` / `]b` | Previous / next buffer |
| **Buffers** | `<leader>bd` / `<leader>bo` | Delete current / other buffers |
| **File Tree** | `<leader>e` | Toggle Neo-tree |
| **Telescope** | `<leader>ff` / `<leader>fg` | Find files / live grep |
| **Telescope** | `<leader>fb` / `<leader>fh` | Buffers / help tags |
| **LSP & Format** | `<leader>gd` / `<leader>gr` | Go to definition / references |
| **LSP & Format** | `<leader>ca` / `<leader>gf` | Code action / format buffer |
| **Debugging** | `<F5>` / `<F10>` / `<F11>` / `<F12>` | Continue / step over / into / out |
| **Debugging** | `<leader>db` / `<leader>dr` | Toggle breakpoint / open REPL |
| **Notifications** | `<leader>n` / `<leader>un` | Notification history / dismiss all |
