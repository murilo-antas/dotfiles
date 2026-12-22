# Neovim Configuration

Personal Neovim configuration stowed to `~/.config/nvim`. See the [root README](../README.md) for general GNU Stow instructions.

## Requirements

### Core Dependencies

- **Neovim `>= 0.13`** — required for built-in `vim.pack` (`:packupdate` / `:packdel`), `dir` browser, `vim._core.ui2`, `'autocomplete'`, `nvim.undotree`, `nvim.difftool`, `roslyn.nvim`, and the native `vim.lsp.config` / `vim.lsp.enable` API.
- **Git** — used by `vim.pack` to install and update plugins.
- **ripgrep (`rg`)** — required for Telescope `live_grep` (`<leader>fg`).
- **C compiler (`gcc` or `clang`), `make`, `curl`, `tar`, `unzip`, `tree-sitter-cli`** — required to compile `nvim-treesitter` (`main` branch) parsers and download `mason.nvim` packages. (`tree-sitter-cli` can also be installed via `:MasonInstall tree-sitter-cli`.)
- **Python 3** — runtime for Python DAP (`debugpy`, via Mason) and tooling.
- **Rust toolchain (`cargo`/`rustup`)** — provides `rustfmt` for formatting; `rust-analyzer` itself is installed via Mason.
- **[Nerd Font](https://www.nerdfonts.com/)** — required in your terminal for file/UI icons (`mini.icons`, `telescope.nvim`).

### Optional / Recommended Dependencies

- **`fd` (`fd-find` on Debian/Ubuntu)** — faster file search in Telescope.

> **Note:** A system `lua` package is **not** required. Neovim bundles its own LuaJIT runtime, and no LuaRocks/`hererocks` setup is needed.

### Install Examples

#### macOS (Homebrew)

```bash
# Required (Xcode Command Line Tools provides clang/make: xcode-select --install)
brew install neovim git ripgrep tree-sitter-cli

# Recommended / Optional
brew install fd
brew install --cask font-jetbrains-mono-nerd-font
```

#### Ubuntu / Debian (`apt`)

```bash
sudo apt update
sudo apt install -y git ripgrep fd-find build-essential curl unzip tar
```

> **Neovim version note:** Many Debian/Ubuntu `apt` repositories ship Neovim `< 0.13`. Install Neovim `>= 0.13` from the [official Neovim releases](https://github.com/neovim/neovim/releases), Homebrew, or an up-to-date PPA.

#### Arch Linux (`pacman`)

```bash
sudo pacman -S --needed neovim git ripgrep fd base-devel curl unzip tar tree-sitter-cli

# Optional (Nerd Font)
sudo pacman -S --needed ttf-jetbrains-mono-nerd
```

#### Fedora (`dnf`)

```bash
sudo dnf install -y neovim git ripgrep fd-find gcc make curl unzip tar
```

## Language Tooling (LSP, DAP, Formatters & Linters)

- **Automatically installed via Mason:**
  - LSP servers (installed via `mason-tool-installer.nvim`, enabled natively via `vim.lsp.enable`): `lua_ls` (`lua-language-server`), `gopls`, `ts_ls` (`typescript-language-server`), `rust_analyzer` (`rust-analyzer`), `pyright`, `html` (`html-lsp`), `cssls` (`css-lsp`), plus `roslyn` (managed by `roslyn.nvim` — see below)
  - DAP adapters (via `mason-nvim-dap.nvim`): `codelldb`, `debugpy` (plus `coreclr` / `netcoredbg` — see the workaround below)
  - Formatters & linters (via `mason-tool-installer.nvim`): `stylua`, `prettier`, `golangci-lint`, `ruff`
- **Other tools** (from your language toolchain):
  - **C# / .NET:** `.NET SDK` (`.NET 10+` recommended)
  - **Go:** `go` (`gofmt` is part of the Go distribution)
  - **JavaScript / TypeScript / HTML / CSS:** `node` / `npm`
  - **Rust:** `cargo` / `rustup` (provides `rustfmt`)
  - **Python:** `python3`
- Formatting is handled by `conform.nvim` (format-on-save is enabled) and linting by `nvim-lint` (`golangci-lint`, `ruff`).

### C# / Roslyn (`roslyn.nvim`)

C# and Razor/CSHTML files use [`seblyng/roslyn.nvim`](https://github.com/seblyng/roslyn.nvim) backed by Microsoft's official Roslyn language server.

- `lua/plugins/lsp-config.lua` registers the [`Crashdummyy/mason-registry`](https://github.com/Crashdummyy/mason-registry) alongside the official `mason-org/mason-registry` so Mason can install the up-to-date `roslyn` package (which tracks the VS Code C# extension release and provides the `roslyn-language-server` executable expected by `roslyn.nvim`).
- `mason-tool-installer.nvim` in `lua/plugins/formatting.lua` installs `roslyn` automatically on startup.
- Because `vim.lsp.enable()` only enables servers explicitly listed in `lua/plugins/lsp-config.lua`, `roslyn_ls` is never started alongside `roslyn.nvim`'s `roslyn` client.
- C# formatting uses Roslyn LSP formatting via `conform.nvim`'s `lsp_format = "fallback"`.
- The `.NET SDK` (`.NET 10+` recommended) is required to load projects.

Verify by opening a `.cs` file in a project with a `.sln` or `.csproj` and checking that `roslyn` appears in `:checkhealth vim.lsp`, `:checkhealth roslyn`, or `vim.lsp.get_clients()`. In repositories with multiple solutions, use `:Roslyn target` to switch between them.

### NetCoreDbg on Apple Silicon (plugin-managed workaround)

Mason's `netcoredbg` package is currently broken on macOS: its registry entry maps both `darwin_arm64` and `darwin_x64` to `netcoredbg-osx-amd64.tar.gz`, an asset that does not exist in `Samsung/netcoredbg` v3.2.0-1092 releases (macOS provides `netcoredbg-osx-arm64.zip` instead), so `:MasonInstall netcoredbg` fails with a 404.

On Apple Silicon, `lua/config/pack.lua` adds [`Cliffback/netcoredbg-macOS-arm64.nvim`](https://github.com/Cliffback/netcoredbg-macOS-arm64.nvim) (guarded by `is_mac_arm64`), and `lua/plugins/debugging.lua` calls `require("netcoredbg-macOS-arm64").setup()`. This bundles a native `arm64` `netcoredbg` binary and configures `dap.adapters.coreclr`, `dap.adapters.netcoredbg`, and `dap.configurations.cs`.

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

- `vim.pack` prompts once to confirm installing all plugins locked in `nvim-pack-lock.json`.
- `PackChanged` hooks compile `telescope-fzf-native.nvim` and run `:TSUpdate` for `nvim-treesitter`.
- `mason-tool-installer` and `mason-nvim-dap` install the LSP servers, DAP adapters, and formatters/linters listed above.
- `nvim-treesitter` compiles parsers (`:TSUpdate`).

Run `:checkhealth` (or `:checkhealth vim.pack`) inside Neovim to confirm all required tools and plugins are healthy.

### Plugin Management (`vim.pack`)

- `:packupdate` — download updates and open the review buffer (`:write` to apply, `q` or `:quit` to cancel).
- `:packupdate ++offline` — inspect installed plugins without hitting the network.
- `:packupdate ++lockfile` — sync installed plugin revisions to `nvim-pack-lock.json`.
- `:packdel ++all` — remove inactive plugins that are no longer declared in `lua/config/pack.lua`.
- `:checkhealth vim.pack` — check plugin installation health.

## Built-in Neovim Features Used

- **Plugin manager:** `vim.pack`
- **Completion & snippets:** `vim.lsp.completion`, `'autocomplete'`, `'pumborder'`, `vim.snippet`
- **UI & tools:** `vim._core.ui2` (non-blocking messages/cmdline/pager), default `'statusline'`, `dir` directory browser, `nvim.undotree` (`:Undotree`), `nvim.difftool` (`:DiffTool`)
- **Editing & LSP:** `vim.lsp.config` / `vim.lsp.enable`, `vim.lsp.buf.document_highlight()`, built-in LSP/diagnostic/buffer mappings, `an`/`in`/`al`/`il` text objects, `vim.loader.enable()`

## Included Plugins (22)

- **Theme & icons:** `catppuccin`, `mini.icons`
- **Search & syntax:** `telescope.nvim`, `telescope-fzf-native.nvim`, `telescope-ui-select.nvim`, `plenary.nvim`, `nvim-treesitter`
- **LSP & formatting:** `mason.nvim`, `mason-tool-installer.nvim`, `nvim-lspconfig`, `roslyn.nvim`, `conform.nvim`, `nvim-lint`
- **Debugging:** `nvim-dap`, `nvim-dap-ui`, `nvim-dap-virtual-text`, `nvim-nio`, `mason-nvim-dap.nvim`, `netcoredbg-macOS-arm64.nvim` (Apple Silicon)
- **QoL:** `which-key.nvim`, `gitsigns.nvim`, `mini.surround`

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
| `n` | `-` | Open parent directory (built-in `dir` browser) |
| `n` | `q` | Close window (in `qf`, `help`, `man`, and `nvim-pack` buffers) |
| cmd | `:Undotree` / `:DiffTool` | Visual undo tree / directory diff viewer (built-in opt-in packages) |

### Buffers (built-in & `keymaps.lua`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `<S-h>` / `[b` | Previous buffer |
| `n` | `<S-l>` / `]b` | Next buffer |
| `n` | `[B` / `]B` | First / last buffer |
| `n` | `<leader>bb` | Switch to alternate buffer |
| `n` | `<leader>bd` | Delete current buffer (preserves window layout) |
| `n` | `<leader>bo` | Delete other buffers |
| `n` | `<leader>bD` | Delete all buffers |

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

Most LSP and diagnostic mappings use Neovim `0.11+` built-in defaults (active when an LSP server attaches).

| Mode | Keymap | Action |
| --- | --- | --- |
| `n` | `gd` | Go to definition |
| `n` | `grr` | Go to references (built-in) |
| `n` | `gri` | Go to implementation (built-in) |
| `n` | `grt` | Go to type definition (built-in) |
| `n` | `gra` | Code action (built-in) |
| `n` | `grn` | Rename symbol (built-in) |
| `n` | `grx` | Run codelens (built-in) |
| `n` | `gO` | Document symbols (built-in) |
| `n` | `K` | Hover documentation (built-in) |
| `i`, `s` | `<C-s>` | Signature help (built-in) |
| `n` | `[d` / `]d` / `[D` / `]D` | Previous / next / first / last diagnostic with float (built-in) |
| `n` | `<leader>gf` | Format buffer (also formats on save via `conform.nvim`) |

### Completion & Snippets (built-in `vim.lsp.completion` & `vim.snippet`)

| Mode | Keymap | Action |
| --- | --- | --- |
| `i` | `<C-Space>` | Trigger LSP completion menu |
| `i` | `<C-n>` / `<C-p>` | Next / previous completion item |
| `i` | `<C-y>` | Confirm selected completion item (`<CR>` inserts newline) |
| `i` | `<C-e>` | Cancel completion menu |
| `i`, `s` | `<Tab>` / `<S-Tab>` | Jump to next / previous snippet placeholder |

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
