#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

pm-apt() {
	command -v apt &>/dev/null || return 0
	sudo apt update
	sudo apt full-upgrade --assume-yes
	sudo apt autoremove --purge
}

pm-dnf() {
	:q command -v dnf &>/dev/null || return 0
	sudo dnf --assumeyes makecache
	sudo dnf --assumeyes upgrade
}

pm-flatpak() {
	command -v flatpak &>/dev/null || return 0
	flatpak update --assumeyes
	flatpak uninstall --assumeyes --unused
}

pm-homebrew() {
	command -v brew &>/dev/null || return 0
	brew update
	brew upgrade --yes
	brew autoremove
	brew cleanup --prune=all --scrub
}

pm-mise() {
	command -v mise &>/dev/null || return 0
	mise upgrade --prune
}

pm-snap() {
	command -v snap &>/dev/null || return 0
	sudo snap refresh
}

run-package-manager() {
	local package_manager="$1"
	echo "*** PACKAGE MANAGER ${package_manager} ***"
	"pm-$1"
	echo
}

readarray -t PACKAGE_MANAGERS < <(
	# shellcheck disable=SC2312
	awk -F 'pm-|[(]' '/^pm-.*\(\) \{$/ {print $2}' "${BASH_SOURCE[0]}"
)

case "${1:-ALL}" in
ALL)
	echo "${PACKAGE_MANAGERS[@]}"
	for package_manager in "${PACKAGE_MANAGERS[@]}"; do
		run-package-manager "${package_manager}"
	done
	;;

*)
	available=$(
		IFS=' '
		echo "${PACKAGE_MANAGERS[*]}"
	)

	# shellcheck disable=SC2076
	if [[ " ${available} " =~ " $1 " ]]; then
		run-package-manager "$1"
	else
		help=$(
			IFS='|'
			echo "ALL|${PACKAGE_MANAGERS[*]}"
		)
		>&2 echo "Usage: ${BASH_SOURCE[0]} [${help}]"
		exit 1
	fi
	;;
esac
