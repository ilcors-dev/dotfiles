#!/bin/bash
# Bootstrap these dotfiles on macOS or Debian/Ubuntu.
#
# Usage: ./bootstrap.sh [module ...]
#
# Without arguments, the script installs the core packages and the optional
# modules listed in ~/.config/dotfiles/modules. With arguments, it saves the
# named modules to that file first. Run it again at any time: every step is
# idempotent.
#
# Optional modules:
#   ghostty           Ghostty configuration (+ terminal fonts on macOS)
#   powerlog          power-log/power-report and their launchd agent (macOS)
#   keyboard-layouts  EurKey layout in /Library/Keyboard Layouts (macOS, sudo)

set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "$0")" && pwd)"
MODULES_FILE="$HOME/.config/dotfiles/modules"
OS="$(uname -s)"

BREW_PACKAGES=(
	stow
	starship
	zsh-autosuggestions
	neovim
	fd
	ripgrep
	tree-sitter-cli
	node
	uv
	bun
	rtk
	lazygit
	git-delta
	prettierd
	eslint_d
	markdownlint-cli
	copilot-language-server
)
BREW_CASKS=()
APT_PACKAGES=(build-essential procps curl file git zsh unzip)
STOW_PACKAGES=(zsh starship nvim executables)
# --no-folding keeps files that tools and scripts create in these directories
# (sessions, state, allowed_signers) out of the repository.
STOW_NO_FOLDING_PACKAGES=(git lazygit agents omp)
POST_STEPS=()

fail() {
	printf 'Error: %s\n' "$1" >&2
	exit 1
}

require_macos() {
	[[ "$OS" == Darwin ]] || fail "module '$1' works only on macOS"
}

enable_module() {
	case "$1" in
		ghostty)
			STOW_PACKAGES+=(ghostty)
			if [[ "$OS" == Darwin ]]; then
				BREW_CASKS+=(font-ioskeley-mono font-fira-code-nerd-font)
			else
				# Clipboard tools for Neovim on a Wayland or X11 desktop.
				APT_PACKAGES+=(wl-clipboard xclip)
				POST_STEPS+=(ghostty_linux_note)
			fi
			;;
		powerlog)
			require_macos "$1"
			STOW_PACKAGES+=(powerlog)
			POST_STEPS+=(load_powerlog_agent)
			;;
		keyboard-layouts)
			require_macos "$1"
			POST_STEPS+=(stow_keyboard_layouts)
			;;
		*)
			fail "unknown module '$1'"
			;;
	esac
}

ghostty_linux_note() {
	echo "Install Ghostty and the 'Ioskeley Mono' font by hand: Homebrew has no Linux casks for them."
}

load_powerlog_agent() {
	local plist="$HOME/Library/LaunchAgents/dev.ilcors.powerlog.plist"
	if ! launchctl print "gui/$(id -u)/dev.ilcors.powerlog" &>/dev/null; then
		echo "Loading the powerlog launchd agent..."
		launchctl bootstrap "gui/$(id -u)" "$plist"
	fi
}

stow_keyboard_layouts() {
	echo "Installing keyboard layouts (sudo)..."
	sudo stow -R -d "$DOTFILES" -t "/Library/Keyboard Layouts" keyboard-layouts
}

load_brew() {
	local prefix
	for prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
		if [[ -x "$prefix/bin/brew" ]]; then
			eval "$("$prefix/bin/brew" shellenv)"
			return 0
		fi
	done
	return 1
}

if [[ $# -gt 0 ]]; then
	for module in "$@"; do
		enable_module "$module"
	done
	mkdir -p "$(dirname "$MODULES_FILE")"
	printf '%s\n' "$@" > "$MODULES_FILE"
elif [[ -f "$MODULES_FILE" ]]; then
	while read -r module; do
		[[ -n "$module" ]] && enable_module "$module"
	done < "$MODULES_FILE"
fi

case "$OS" in
	Darwin) ;;
	Linux)
		command -v apt-get &>/dev/null || fail "only Debian-based Linux distributions are supported"
		echo "Installing system packages with apt (sudo)..."
		sudo apt-get update
		sudo apt-get install -y "${APT_PACKAGES[@]}"
		;;
	*)
		fail "unsupported operating system: $OS"
		;;
esac

if ! load_brew; then
	echo "Installing Homebrew..."
	NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	load_brew || fail "Homebrew installation not found"
fi

echo "Installing packages: ${BREW_PACKAGES[*]}..."
brew install "${BREW_PACKAGES[@]}"
if [[ ${#BREW_CASKS[@]} -gt 0 ]]; then
	echo "Installing casks: ${BREW_CASKS[*]}..."
	brew install --cask "${BREW_CASKS[@]}"
fi

echo "Linking dotfiles: ${STOW_PACKAGES[*]} ${STOW_NO_FOLDING_PACKAGES[*]}..."
stow -R -d "$DOTFILES" -t "$HOME" "${STOW_PACKAGES[@]}"
stow -R --no-folding -d "$DOTFILES" -t "$HOME" "${STOW_NO_FOLDING_PACKAGES[@]}"
# `git config --global` writes to ~/.config/git/config when ~/.gitconfig is
# absent, which replaces the stowed link. An empty ~/.gitconfig takes the writes.
[[ -e "$HOME/.gitconfig" ]] || touch "$HOME/.gitconfig"

echo "Installing uv-managed Python 3.13..."
uv python install 3.13 --default

if [[ -x "$HOME/.local/bin/ty" ]]; then
	echo "Upgrading ty..."
	uv tool upgrade ty
else
	echo "Installing ty..."
	uv tool install ty@latest
fi

echo "Installing oh-my-pi..."
bun install -g @oh-my-pi/pi-coding-agent

echo "Installing oh-my-pi rtk extension..."
rtk init -g --agent omp

for step in ${POST_STEPS[@]+"${POST_STEPS[@]}"}; do
	"$step"
done

if [[ "$OS" == Darwin ]]; then
	defaults write com.apple.screencapture location /tmp
	killall SystemUIServer
else
	zsh_path="$(command -v zsh)"
	user="$(id -un)"
	if [[ "$(getent passwd "$user" | cut -d: -f7)" != "$zsh_path" ]]; then
		echo "Setting zsh as the login shell..."
		sudo chsh -s "$zsh_path" "$user"
	fi
fi
