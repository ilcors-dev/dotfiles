# dotfiles

Managed using GNU stow. Works on macOS and Debian-based Linux.

## Install

Clone this repository to `~/src/dotfiles`, then run:

```bash
./bootstrap.sh [module ...]
```

The script installs the system prerequisites (`apt` on Linux), Homebrew, and
the core tools. Then it links the core packages into `~`:
`zsh starship nvim executables` and, with `--no-folding`,
`git lazygit agents omp`. On Linux it also sets zsh as the login shell.

Optional modules are installed only when you name them:

| Module | Platform | Content |
|---|---|---|
| `ghostty` | macOS, Linux | Ghostty configuration; terminal fonts on macOS. On Linux, `wl-clipboard` and `xclip` for the Neovim clipboard (install Ghostty and fonts by hand) |
| `powerlog` | macOS | `power-log`, `power-report`, and the launchd agent that samples every 60s |
| `keyboard-layouts` | macOS | EurKey layout in `/Library/Keyboard Layouts` (asks for sudo) |

The script saves the named modules to `~/.config/dotfiles/modules`. Later runs
without arguments reuse that list. Run the script again at any time; every step
is idempotent.

On a remote host (SSH, or a Linux host without a display), Neovim copies to the
local clipboard with OSC 52. `p` pastes the last Neovim yank; paste the local
clipboard with the terminal paste shortcut.

`update-all` (from `executables`) upgrades every installed Homebrew package,
uv tools, Neovim plugins, Mason packages, and Tree-sitter parsers.

The `git` package links the shared settings to `~/.config/git/config`. Keep
the identity and signing settings in `~/.gitconfig`, which stays local:
`git config --global` and `setup-git-signing.sh` write there.

To unlink a package: `stow -D -t ~ <package>`.

## powerlog

The `powerlog` module installs `~/Library/LaunchAgents/dev.ilcors.powerlog.plist`,
which runs `power-log` every 60s into `~/.local/share/powerlog/` (untracked).
The bootstrap loads the agent with `launchctl bootstrap`.
`power-report [days]` prints day-by-day kWh with an ASCII chart.
CSV schema (`~/.local/share/powerlog/power-<year>.csv`):
| column | unit | meaning |
|---|---|---|
| `timestamp` | ISO-8601 | sample time |
| `boottime` | epoch sec | reboot detection; report starts a new segment on change |
| `wall_acc_mJ` | mJ odometer | wall-drawn energy; frozen on battery; **bill ledger** via deltas ÷ 3.6e9 |
| `sys_acc_mJ` | mJ odometer | energy the Mac consumed, counts through sleep; **consumption ledger** |
| `inp_mW` / `sys_mW` / `wall_mW` | mW instant | debug/context only, never billed (staircase sensor); folded ≥ 0 |
| `batt_mW` | mW instant, signed | `>0` charging, `<0` discharging |
Rules: kWh from accumulator deltas only; backward step (wrap or SMC reset) → new
segment, gap Δ=0 + flagged; sleep needs no interpolation (SMC counts through it).

## Agents and omp

The `agents` package installs shared skills into `~/.agents/skills`.

The `omp` package links `~/.omp/agent/config.yml`, `~/.omp/agent/AGENTS.md`,
`~/.omp/agent/writer.md`;
`--no-folding` keeps sessions, databases, and
logs out of the repository. omp writes `/settings` changes through the link, so
they show up as diffs here. `AGENTS.md` holds the user-level instructions for
every omp session and subagent; it imports `writer.md`, which imports the
`write-docs` skill from `agents`, so stow `agents` together with `omp`.
`bootstrap.sh` installs omp with Bun and the rtk extension.
`omp/.stow-local-ignore` keeps omp's untracked
`config.yml.lock` out of the stow.
Provider logins and MCP OAuth tokens live in `~/.omp/agent/agent.db` and are
not tracked: run `/login` after restoring.

Optional private configuration can provide `~/.zsh/local.zsh` and
`~/.config/local-nvim-work.lua`. The public packages work without them.
`config.yml` adds `AGENTS.local.md` to `contextFiles.extra`, so an untracked
`AGENTS.local.md` beside a project `AGENTS.md` loads as extra project guidance.

The default agent executable for the `<leader>o1`, `<leader>o2`, and
`<leader>o3` terminals is configured in
`nvim/.config/nvim/lua/config/options.lua`:

```lua
vim.g.terminal_manager_agent_command = "omp"
```

