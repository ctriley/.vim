This is a settings file for the Vim text editor. It has been tested on macOS and Ubuntu.

Installation
-------------------
`cd ~ && git clone git@github.com:ctriley/.vim.git`

`cd .vim && git submodule update --init --recursive`

In vim execute `:PluginInstall`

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
