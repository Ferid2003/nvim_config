# Neovim config

Neovim setup for Java/Spring Boot, web, Rust and Kubernetes work, managed with [lazy.nvim](https://github.com/folke/lazy.nvim).

Config is the copy of https://github.com/unknownkoder/Java-FullStack-NeoVim-Configuration with minor adjustments and fixes for new nvim versions. Some features are inspired by https://github.com/craftzdog/dotfiles.

## Requirements

- Neovim 0.12+
- `git`, `curl`, `tar`, a C compiler and the `tree-sitter` CLI 0.26.1+ (from the package manager, not npm)
- `ripgrep` and `fd` for searching
- Node.js and npm for most language servers
- JDK 21+ for Java
- A [Nerd Font](https://www.nerdfonts.com/) and an emoji font

Optional:

- `lazygit` for the git UI
- [`opencode`](https://opencode.ai/) v2+ for the AI sidebar
- `kitty` to open opencode in its own window
- `rustfmt` to format Rust, `rust-src` to jump into the Rust standard library

On Arch:

```sh
sudo pacman -S --needed neovim git curl tar gcc tree-sitter-cli ripgrep fd nodejs npm lazygit opencode noto-fonts-emoji
```

## Installation

```sh
git clone https://github.com/Ferid2003/nvim_config.git ~/.config/nvim
nvim
```

Plugins, parsers, language servers and formatters are installed on the first start. The Java debugging, testing and Spring Boot tools have to be installed by hand:

```vim
:MasonInstall java-debug-adapter java-test vscode-spring-boot-tools
```

## Languages

| Language               | Language server                           | Formatter            | Linter     |
| ---------------------- | ----------------------------------------- | -------------------- | ---------- |
| Java                   | jdtls                                     | jdtls (Google style) |            |
| JavaScript, TypeScript | ts_ls                                     | prettier             | eslint_d   |
| HTML, CSS              | html, cssls                               | prettier             |            |
| JSON                   | jsonls                                    | prettier             |            |
| YAML, Kubernetes       | yamlls                                    | prettier             |            |
| Helm                   | helm_ls                                   |                      |            |
| Docker, Compose        | dockerls, docker_compose_language_service |                      |            |
| Bash                   | bashls                                    | shfmt                | shellcheck |
| Rust                   | rust_analyzer                             | rustfmt              |            |
| Lua                    | lua_ls                                    | stylua               |            |
| Markdown               |                                           | prettier             |            |

- Files are formatted on save, except Java, which is only formatted with `<leader>cf`.
- YAML files with `apiVersion` and `kind` are validated against the Kubernetes schemas, whatever the file is called.
- `eslint_d` only runs in projects with an ESLint config file.
- One jdtls server is shared by all the services in a git repository.
- Spring `.properties` files have completion for the common application properties.

## Keymaps

`<leader>` is the space key. Press it and wait to see the available keys.

### Find and files

| Key                         | Action                                         |
| --------------------------- | ---------------------------------------------- |
| `<leader>ff` / `<leader>fg` | Find files / search text                       |
| `<leader>fb` / `<leader>f.` | Open buffers / recent files                    |
| `<leader>fd` / `<leader>fr` | Diagnostics / resume last search               |
| `<leader>e`                 | Toggle the file explorer                       |
| `<S-m>` / `<Tab>`           | Mark file with Harpoon / open the Harpoon menu |
| `<leader>yf` / `<leader>yp` | Copy relative / absolute path with line number |

### Code

| Key                              | Action                                         |
| -------------------------------- | ---------------------------------------------- |
| `<leader>cd` / `<leader>cD`      | Go to definition / declaration                 |
| `<leader>cr` / `<leader>ci`      | References / implementations                   |
| `<leader>ch` / `<leader>ca`      | Documentation / code actions                   |
| `<leader>cR`                     | Rename                                         |
| `<leader>cf` / `<leader>cF`      | Format / toggle format on save                 |
| `<leader>/`                      | Toggle comment                                 |
| `za` / `zM` / `zR`               | Toggle fold / close all / open all             |
| `<C-CR>` (insert) / `<leader>cp` | Accept Copilot suggestion / open Copilot panel |

### Git

| Key                         | Action                                              |
| --------------------------- | --------------------------------------------------- |
| `<leader>gg`                | lazygit                                             |
| `]c` / `[c`                 | Next / previous change                              |
| `<leader>gh`                | Preview change                                      |
| `<leader>gs` / `<leader>gr` | Stage or unstage / reset change (or selected lines) |
| `<leader>gl` / `<leader>gb` | Blame line / file                                   |
| `<leader>ga` / `<leader>gA` | Add current file / all files                        |
| `<leader>gc` / `<leader>gp` | Commit / push                                       |

### Java, Spring and debugging

| Key                                        | Action                                                 |
| ------------------------------------------ | ------------------------------------------------------ |
| `<leader>Jr` / `<leader>Jk`                | Run Spring Boot / kill the service on a port           |
| `<leader>Jt` / `<leader>JT`                | Test method / class                                    |
| `<leader>Jc` / `<leader>Ji` / `<leader>Je` | Create class / interface / enum                        |
| `<leader>Jo`                               | Organize imports                                       |
| `<leader>Jv` / `<leader>JC` / `<leader>Jm` | Extract variable / constant / method                   |
| `<leader>Ju`                               | Update project config                                  |
| `<leader>Mm` / `<leader>Mf`                | Maven projects / favorite commands                     |
| `<leader>si` / `<leader>sg`                | Spring Initializr / generate project                   |
| `<leader>dt` / `<leader>ds` / `<leader>dc` | Toggle breakpoint / start or continue / close debug UI |

If `<leader>ds` says that discovering main classes took too long, the project is still loading. Try again after a few seconds.

### opencode

| Key                    | Action                                                             |
| ---------------------- | ------------------------------------------------------------------ |
| `<leader>.` or `<C-.>` | Toggle the sidebar                                                 |
| `<leader>ac`           | Start with the last session                                        |
| `<leader>as` or `go`   | Send the selection                                                 |
| `goo`                  | Send the current line                                              |
| `<leader>ab`           | Add the current file, or the file under the cursor in the explorer |
| `<leader>aw`           | Open in a separate kitty window with a smaller font                |
| `<M-=>` / `<M-->`      | Make the sidebar wider / narrower                                  |

The sidebar remembers its width. Save files before sending them, opencode reads them from disk.

### Markdown and windows

| Key                             | Action                                           |
| ------------------------------- | ------------------------------------------------ |
| `<leader>mt` / `<leader>ms`     | Toggle markdown rendering / side by side preview |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Move between windows                             |
| `<leader>wv` / `<leader>wh`     | Split vertically / horizontally                  |
| `<leader>` + arrow keys         | Resize window                                    |
| `+` / `-`                       | Increment / decrement number                     |

`p` pastes the last yank and ignores deleted text.

## Structure

```
init.lua            entry point, sets up lazy.nvim
lua/config/         options, keymaps, autocommands, jdtls, lazygit and the opencode sidebar
lua/custom/         completion source for Spring properties
lua/plugins/        one file per plugin or topic
lang_servers/       Java formatter style
```

## Ideas

Desired plugins for future implementations:

1. https://github.com/fedepujol/move.nvim
