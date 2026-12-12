#!/usr/bin/env bash
# Set up everything this Neovim config needs.
#
#   ./bootstrap.sh            check system tools, then install (or update to
#                             the newest version) plugins, mason tools and
#                             treesitter parsers
#   ./bootstrap.sh --install  also install missing system tools first
#                             (pacman on Arch/CachyOS, rustup for Rust tools)
#   ./bootstrap.sh --check    only check system tools
#
# The list of dependencies lives in lua/config/deps.lua.
# Inside Neovim, :checkhealth config runs the same checks.

set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
mode=setup
case "${1:-}" in
"") ;;
--install) mode=install ;;
--check) mode=check ;;
-h | --help)
	sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
	exit 0
	;;
*)
	echo "unknown option: $1 (try --help)" >&2
	exit 2
	;;
esac

bold=$'\e[1m' red=$'\e[31m' yellow=$'\e[33m' green=$'\e[32m' reset=$'\e[0m'
[ -t 1 ] || bold='' red='' yellow='' green='' reset=''

if ! command -v nvim >/dev/null 2>&1; then
	echo "${red}Neovim is not installed.${reset} Install it first (Arch/CachyOS: sudo pacman -S neovim)." >&2
	exit 1
fi

# Neovim must find this config: it has to live in $XDG_CONFIG_HOME/<name>
# (NVIM_APPNAME=<name> for anything other than "nvim").
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
if [ "$(dirname "$here")" != "$config_home" ]; then
	echo "${red}This config must be in $config_home/<name> (normally $config_home/nvim), not $here.${reset}" >&2
	exit 1
fi
export NVIM_APPNAME
NVIM_APPNAME=$(basename "$here")

# ── system tools ─────────────────────────────────────────────────────────

check_system() {
	# "|"-separated lines: required/optional, name, pacman pkg, rustup component, why
	nvim --clean --headless -l "$here/lua/config/deps.lua" || true
}

print_missing() {
	local missing=$1
	if [ -z "$missing" ]; then
		echo "${green}All system tools found.${reset}"
		return
	fi
	echo "${bold}Missing system tools:${reset}"
	while IFS='|' read -r kind name pkg _ why; do
		if [ "$kind" = required ]; then
			printf '  %s%-9s%s %-15s %s\n' "$red" "$kind" "$reset" "$name" "$why"
		else
			printf '  %s%-9s%s %-15s %s\n' "$yellow" "$kind" "$reset" "$name" "$why"
		fi
	done <<<"$missing"
}

missing=$(check_system)
print_missing "$missing"

if [ -n "$missing" ] && [ "$mode" = install ]; then
	pkgs=() components=()
	while IFS='|' read -r _ name pkg comp _; do
		# Rust tools: prefer rustup when it's in use
		if [ -n "$comp" ] && command -v rustup >/dev/null 2>&1; then
			components+=("$comp")
		elif [ -n "$pkg" ]; then
			pkgs+=("$pkg")
		fi
	done <<<"$missing"

	if [ ${#pkgs[@]} -gt 0 ]; then
		if command -v pacman >/dev/null 2>&1; then
			mapfile -t pkgs < <(printf '%s\n' "${pkgs[@]}" | sort -u)
			echo "${bold}Installing:${reset} ${pkgs[*]}"
			sudo pacman -S --needed "${pkgs[@]}"
		else
			echo "${yellow}No pacman here: install these with your package manager:${reset} ${pkgs[*]}"
		fi
	fi
	if [ ${#components[@]} -gt 0 ]; then
		echo "${bold}Installing rustup components:${reset} ${components[*]}"
		rustup component add "${components[@]}"
	fi

	missing=$(check_system)
	echo
	print_missing "$missing"
fi

if grep -q '^required' <<<"$missing"; then
	echo
	echo "${red}Required tools are missing.${reset} Install them (or run with --install) and try again." >&2
	exit 1
fi
[ "$mode" = check ] && exit 0
if [ -n "$missing" ] && [ "$mode" = setup ]; then
	echo "Optional tools only affect some languages/features; ./bootstrap.sh --install installs them."
fi

# ── Neovim: plugins, mason tools, parsers ───────────────────────────────

echo
echo "${bold}Setting up Neovim ($NVIM_APPNAME)...${reset}"
# plugins first, in their own run, so the main run below loads the new code
nvim --headless --cmd 'let g:bootstrapping = 1' -c 'lua vim.pack.update(nil, { force = true })' -c 'qall!'
nvim --headless --cmd 'let g:bootstrapping = 1' -c 'lua require("config.bootstrap").run()'
