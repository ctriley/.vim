This is a settings file for the Vim text editor. It has been tested on macOS and Ubuntu.

Installation
-------------------
`cd ~ && git clone git@github.com:ctriley/.vim.git`

`cd .vim && git submodule update --init --recursive`

Vim 8 or newer loads the plugins by itself, so there is no plugin manager to
install.

Plugins
-------------------
Plugins are Git submodules in `pack/plugins/start`. Run these from `~/.vim`:

- Add: `git submodule add <url> pack/plugins/start/<name>`
- Update all: `git submodule update --remote`
- Remove: `git rm pack/plugins/start/<name>`

Commit afterwards to record the change.

If you're updating a machine that used the old Vundle setup, run
`git submodule update --init` after pulling. You can then delete what's left in
`bundle/`.

Python, TypeScript and Rust
---------------------------
Completion, go-to-definition, diagnostics and formatting come from language
servers, set up in `plugin/language_servers.vim`. This needs Vim 9.

| Language | Types and navigation | Linting | Formatting |
| --- | --- | --- | --- |
| Python | Pyrefly | Ruff | Ruff |
| TypeScript | the project's TypeScript | oxlint | oxfmt |
| Rust | rust-analyzer | clippy | rustfmt |

Vim uses the versions installed in the project (`.venv`, `node_modules`) and
otherwise the ones on your `PATH`. It skips anything that isn't installed. Each
machine needs these once:

    uv tool install pyrefly
    uv tool install ruff
    npm install -g typescript-language-server
    rustup component add rust-analyzer rust-src clippy rustfmt --toolchain stable

| Key | Action |
| --- | --- |
| `gd`, `gy` | Go to definition, type definition |
| `gr` | List references |
| `K` | Show type and documentation |
| `]d`, `[d` | Next, previous problem |
| `\d` | Show the problem under the cursor |
| `\r`, `\a`, `\f` | Rename, code action, format |

To format on save, or to check Rust without default features, name the project
folders in `~/.vim/local.vim`. Git ignores that file, so create it on each
machine:

    let g:format_on_save_projects = ['my-project']
    let g:rust_no_default_features_projects = ['my-project']

rust-analyzer runs a project's build scripts, so only open Rust code you trust.

Solarized Light and Dark
------------------------
In iTerm2, enable **Use separate colors for light and dark mode** under
**Settings → Profiles → Colors** and choose the corresponding Solarized
preset for each appearance.

Terminal Vim follows the background color reported by your terminal, including
over SSH. It checks on startup, when Vim regains focus or resumes, and every
15 seconds while open. If the terminal doesn't answer the initial color query,
Vim falls back to Dark. GUI Vim starts in Light.

Use `:set background=light` or `:set background=dark` to override detection
for the current session. Restart Vim to resume automatic switching.

Author
-------------------
Connor Riley
