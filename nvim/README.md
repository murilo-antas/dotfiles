# Neovim Configuration

Personal Neovim configuration stowed to `~/.config/nvim`. See the [root README](../README.md) for general GNU Stow instructions.

## Requirements

### Core Dependencies

- **Neovim `>= 0.11`** — required for the native `vim.lsp.config` / `vim.lsp.enable` API used in `lua/plugins/lsp-config.lua`.
- **Git** — bootstraps `lazy.nvim` and installs plugins.
- **ripgrep (`rg`)** — required for Telescope `live_grep` (`<leader>fg`).
- **C compiler (`gcc` or `clang`), `make`, `curl`, `tar`, `unzip`, `tree-sitter-cli`** — required to compile `nvim-treesitter` (`main` branch) parsers and download `mason.nvim` packages. (`tree-sitter-cli` can also be installed via `:MasonInstall tree-sitter-cli`.)
- **Python 3** — runtime for Python DAP (`debugpy`, via Mason) and tooling.
- **Rust toolchain (`cargo`/`rustup`)** — provides `rustfmt` for formatting; `rust-analyzer` itself is installed via Mason.
- **[Nerd Font](https://www.nerdfonts.com/)** — required in your terminal for file/UI icons (`mini.icons`, `neo-tree.nvim`, `lualine.nvim`, `bufferline.nvim`).

### Optional / Recommended Dependencies

- **`fd` (`fd-find` on Debian/Ubuntu)** — faster file search in Telescope.
- **ImageMagick** (plus a graphics-capable terminal such as Kitty, Ghostty, or WezTerm) — enables `3rd/image.nvim` previews in Neo-tree.
- **Ghostscript (`gs`)** — optional for `snacks.image`; required to render PDF files.
- **`tectonic` (or `pdflatex`)** — optional for `snacks.image`; required to render LaTeX math expressions.
- **`mermaid-cli` (`mmdc`)** — optional for `snacks.image`; required to render Mermaid diagrams (recommended via `npm install -g @mermaid-js/mermaid-cli`).

> **Note:** A system `lua` package is **not** required. Neovim bundles its own LuaJIT runtime, and `lazy.nvim` manages any LuaRocks requirements automatically via `hererocks`.

### Install Examples

#### macOS (Homebrew)

```bash
# Required (Xcode Command Line Tools provides clang/make: xcode-select --install)
brew install neovim git ripgrep tree-sitter-cli

# Recommended / Optional
brew install fd imagemagick
brew install --cask font-jetbrains-mono-nerd-font

# Optional (snacks.image PDF / LaTeX / Mermaid rendering)
brew install ghostscript tectonic
npm install -g @mermaid-js/mermaid-cli # or: brew install mermaid-cli
```

#### Ubuntu / Debian (`apt`)

```bash
sudo apt update
sudo apt install -y git ripgrep fd-find build-essential curl unzip tar

# Optional (image previews)
sudo apt install -y imagemagick

# Optional (snacks.image PDF / LaTeX / Mermaid rendering)
sudo apt install -y ghostscript texlive-latex-base # or install tectonic separately
npm install -g @mermaid-js/mermaid-cli
```

> **Neovim version note:** Many Debian/Ubuntu `apt` repositories ship Neovim `< 0.11`. Install Neovim `>= 0.11` from the [official Neovim releases](https://github.com/neovim/neovim/releases), Homebrew, or an up-to-date PPA.

#### Arch Linux (`pacman`)

```bash
sudo pacman -S --needed neovim git ripgrep fd base-devel curl unzip tar tree-sitter-cli

# Optional (image previews & Nerd Font)
sudo pacman -S --needed imagemagick ttf-jetbrains-mono-nerd

# Optional (snacks.image PDF / LaTeX / Mermaid rendering)
sudo pacman -S --needed ghostscript tectonic
npm install -g @mermaid-js/mermaid-cli
```

#### Fedora (`dnf`)

```bash
sudo dnf install -y neovim git ripgrep fd-find gcc make curl unzip tar

# Optional (image previews)
sudo dnf install -y ImageMagick

# Optional (snacks.image PDF / LaTeX / Mermaid rendering)
sudo dnf install -y ghostscript texlive-latex # or install tectonic separately
npm install -g @mermaid-js/mermaid-cli
```

## Language Tooling (LSP, DAP, Formatters & Linters)

- **Automatically installed via Mason:**
  - LSP servers (via `mason-lspconfig.nvim`): `lua_ls`, `gopls`, `ts_ls`, `rust_analyzer`, `pyright` (plus `omnisharp` — see the workaround below)
  - DAP adapters (via `mason-nvim-dap.nvim`): `codelldb`, `debugpy` (plus `coreclr` / `netcoredbg` — see the workaround below)
  - Formatters/linters (via `mason-tool-installer.nvim`): `stylua`, `csharpier`, `prettier`, `golangci-lint`, `ruff`
- **Other tools** (from your language toolchain):
  - **C# / .NET:** `.NET SDK`
  - **Go:** `go` (`gofmt` is part of the Go distribution)
  - **JavaScript / TypeScript:** `node` / `npm`
  - **Rust:** `cargo` / `rustup` (provides `rustfmt`)
  - **Python:** `python3`
- Formatting is handled by `conform.nvim` (format-on-save is enabled) and linting by `nvim-lint` (`golangci-lint`, `ruff`).

### OmniSharp on Apple Silicon (manual install workaround)

Mason's `omnisharp-mono` package is currently broken on macOS: its registry entry downloads `omnisharp-osx.tar.gz`, an asset that no longer exists in OmniSharp v2.0.0 releases (it was renamed to `omnisharp-osx-arm64.tar.gz` / `omnisharp-osx-x64.tar.gz`), so `:MasonInstall omnisharp-mono` fails with a 404. The `.NET SDK` is still required for the server to load projects.

Install it manually into Mason's layout instead:

```bash
# Apple Silicon (use omnisharp-osx-x64.tar.gz on Intel)
curl -L -o /tmp/omnisharp-osx-arm64.tar.gz \
  "https://github.com/OmniSharp/omnisharp-roslyn/releases/download/v2.0.0/omnisharp-osx-arm64.tar.gz"

mkdir -p ~/.local/share/nvim/mason/packages/omnisharp-mono
tar xzf /tmp/omnisharp-osx-arm64.tar.gz -C ~/.local/share/nvim/mason/packages/omnisharp-mono

ln -sf ../packages/omnisharp-mono/omnisharp ~/.local/share/nvim/mason/bin/omnisharp
ln -sf ../packages/omnisharp-mono/omnisharp ~/.local/share/nvim/mason/bin/omnisharp-mono
```

The config accounts for this: `omnisharp` is omitted from `mason-lspconfig`'s `ensure_installed` (so Mason won't fail trying to install it on startup), `automatic_enable = { exclude = { "omnisharp", "omnisharp_mono" } }` prevents duplicate auto-enabled servers, and `lua/plugins/lsp-config.lua` defines a single explicit `vim.lsp.config("omnisharp", …)` + `vim.lsp.enable("omnisharp")`. If Mason's registry is fixed upstream, add `"omnisharp"` back to `ensure_installed` and remove the exclude and explicit enable.

Verify by opening a `.cs` file in a project with a `.csproj` and checking that `omnisharp` appears in `:LspInfo` / `vim.lsp.get_clients()` (initialization can take ~30–60s while the project loads).

### NetCoreDbg on Apple Silicon (plugin-managed workaround)

Mason's `netcoredbg` package is currently broken on macOS: its registry entry maps both `darwin_arm64` and `darwin_x64` to `netcoredbg-osx-amd64.tar.gz`, an asset that does not exist in `Samsung/netcoredbg` v3.2.0-1092 releases (macOS provides `netcoredbg-osx-arm64.zip` instead), so `:MasonInstall netcoredbg` fails with a 404.

On Apple Silicon, `lua/plugins/debugging.lua` uses [`Cliffback/netcoredbg-macOS-arm64.nvim`](https://github.com/Cliffback/netcoredbg-macOS-arm64.nvim) (guarded with `cond = is_mac_arm64`), which bundles a native `arm64` `netcoredbg` binary and configures `dap.adapters.coreclr`, `dap.adapters.netcoredbg`, and `dap.configurations.cs` via `require("netcoredbg-macOS-arm64").setup()`.

`mason-nvim-dap` omits `"coreclr"` from `ensure_installed` and excludes it from `automatic_installation` on macOS so Mason won't fail trying to install it on startup (other platforms still use Mason automatically). If Mason's registry is fixed upstream, remove the `netcoredbg-macOS-arm64.nvim` plugin spec and restore `"coreclr"` / `automatic_installation = true` on macOS.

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
- `mason-lspconfig`, `mason-nvim-dap`, and `mason-tool-installer` install the LSP servers, DAP adapters, and formatters/linters listed above.
- `nvim-treesitter` compiles parsers (`:TSUpdate`).

Run `:checkhealth` inside Neovim to confirm all required tools and plugins are healthy.

## Included Plugins

- **Plugin manager:** `lazy.nvim`
- **Theme & UI:** `catppuccin`, `lualine.nvim`, `bufferline.nvim`, `mini.icons`, `snacks.nvim`, `neo-tree.nvim`
- **Search & Syntax:** `telescope.nvim`, `telescope-fzf-native.nvim`, `telescope-ui-select.nvim`, `nvim-treesitter`
- **LSP, Completion & Formatting:** `mason.nvim`, `mason-lspconfig.nvim`, `mason-tool-installer.nvim`, `nvim-lspconfig`, `conform.nvim`, `nvim-lint`, `nvim-cmp`, `LuaSnip`
- **Debugging:** `nvim-dap`, `nvim-dap-ui`, `nvim-dap-virtual-text`, `mason-nvim-dap.nvim`
- **QoL:** `which-key.nvim`, `gitsigns.nvim`, `mini.surround`, `mini.ai`

## Keyboard Shortcuts

**Leader key:** `<Space>` · **Local leader:** `\`

Press `<Space>` and pause briefly to browse grouped leader mappings via `which-key.nvim`.

### General, Windows & Terminal

| Mode | Keymap | Action |
| --- | --- | --- |
| `n`, `t` | `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move to left / below / above / right window |
| `t` | `<Esc><Esc>` | Exit terminal mode (keeps `<Esc>` working in TUIs) |
| `n` | `<Esc>` | Clear search highlight |
| `n` | `<leader>w` | Save file |
| `n` | `<leader>q` | Quit |
| `n` | `q` | Close window (in `qf`, `help`, `man`, and `notify` buffers) |

### Buffers (`bufferline.nvim` & `snacks.nvim`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<S-h>` / `[b` | Previous buffer |
| `n` | `<S-l>` / `]b` | Next buffer |
| `n` | `[B` / `]B` | Move buffer left / right |
| `n` | `<leader>bb` | Switch to alternate buffer |
| `n` | `<leader>bp` | Toggle pin buffer |
| `n` | `<leader>bP` | Delete non-pinned buffers |
| `n` | `<leader>bl` / `<leader>br` | Delete buffers to the left / right |
| `n` | `<leader>bd` | Delete current buffer |
| `n` | `<leader>bo` | Delete other buffers |
| `n` | `<leader>bD` | Delete all buffers |

### File Tree (`neo-tree.nvim`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<leader>e` | Toggle Neo-tree |

### Search & Git (`telescope.nvim`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<leader>ff` | Find files |
| `n` | `<leader>fg` | Live grep |
| `n` | `<leader>fb` | Buffers |
| `n` | `<leader>fh` | Help tags |
| `n` | `<leader>fr` | Recent files |
| `n` | `<leader>gs` | Git status |
| `n` | `<leader>gc` | Git commits |

### LSP, Diagnostics & Formatting

LSP and diagnostic mappings are buffer-local and active when an LSP server attaches.

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `gd` | Go to definition |
| `n` | `grr` | Go to references |
| `n` | `K` | Hover documentation |
| `n` | `<leader>ca` | Code action |
| `n` | `<leader>rn` | Rename symbol |
| `n` | `<leader>si` | Signature help |
| `n` | `[d` / `]d` | Previous / next diagnostic (with float) |
| `n` | `<leader>gf` | Format buffer (also formats on save via `conform.nvim`) |

### Completion & Snippets (`nvim-cmp` & `LuaSnip`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `i` | `<C-Space>` | Trigger completion menu |
| `i` | `<C-e>` | Abort completion menu |
| `i` | `<CR>` | Confirm selected completion item |
| `i` | `<C-b>` / `<C-f>` | Scroll completion docs up / down |
| `i`, `s` | `<Tab>` | Expand snippet or jump to next placeholder |
| `i`, `s` | `<S-Tab>` | Jump to previous snippet placeholder |

### Debugging (`nvim-dap`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<F5>` | Continue / start debugging |
| `n` | `<F10>` | Step over |
| `n` | `<F11>` | Step into |
| `n` | `<F12>` | Step out |
| `n` | `<leader>db` | Toggle breakpoint |
| `n` | `<leader>dB` | Set breakpoint |
| `n` | `<leader>lp` | Set log point |
| `n` | `<leader>dr` | Open REPL |
| `n` | `<leader>dl` | Run last debug session |
| `n`, `v` | `<leader>dh` | Hover value widget |
| `n`, `v` | `<leader>dp` | Preview value widget |
| `n` | `<leader>df` | Show stack frames (centered float) |
| `n` | `<leader>ds` | Show scopes (centered float) |

### Notifications (`snacks.nvim`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<leader>n` | Notification history |
| `n` | `<leader>un` | Dismiss all notifications |
