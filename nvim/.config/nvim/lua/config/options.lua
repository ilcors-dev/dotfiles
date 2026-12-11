vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.g.terminal_manager_agent_command = "omp"

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = "a"
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.o.inccommand = "split"
vim.o.cursorline = true
vim.opt.guicursor = {
	"n-v:block",
	"i-c-ci-ve:ver100",
}
vim.o.scrolloff = 10
vim.o.confirm = true
-- Draw with the terminal's 16-color ANSI palette instead of 24-bit RGB so
-- Neovim follows whatever theme the terminal is using. 'background' is set
-- from the terminal's OSC 11 reply before this runs; the scheme re-applies
-- itself whenever 'background' changes.
vim.o.termguicolors = false
vim.cmd.colorscheme("terminal")

-- No permanent command-line row: the cmdline only appears while typing a
-- command, and messages go to ui2's ephemeral floating message window.
vim.o.cmdheight = 0
vim.o.showcmdloc = "statusline"
require("vim._core.ui2").enable({
	msg = {
		targets = "msg",
		msg = { timeout = 4000 },
	},
})

vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2

-- A remote session has no local clipboard tool, and Nvim falls back to OSC 52
-- only when 'clipboard' is empty. Copy through OSC 52 to the local terminal;
-- paste from the unnamed register, because terminals refuse or prompt on OSC 52
-- reads. SSH_TTY is absent when a daemon starts the shell (Tern remote, mosh,
-- tmux), so a host without a display also counts as remote.
local has_display = vim.fn.has("mac") == 1 or vim.env.DISPLAY or vim.env.WAYLAND_DISPLAY
if vim.env.SSH_TTY or not has_display then
	local osc52 = require("vim.ui.clipboard.osc52")
	local function paste()
		return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
	end
	vim.g.clipboard = {
		name = "OSC 52",
		copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
		paste = { ["+"] = paste, ["*"] = paste },
	}
end

vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)
