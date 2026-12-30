#!/usr/bin/env bash

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

require_command() {
    local command_name="$1"

    if command_exists "$command_name"; then
        return
    fi

    echo "Missing required command: $command_name" >&2
    return 1
}

# Brew takes them from my tap, apt needs the repository which the installer of each one adds.
install_own_package() {
    local package="$1"

    if command_exists "$package"; then
        echo "$package is already installed"
        return
    fi

    if command_exists brew; then
        install_brew_packages "Miklakapi/tap/$package"
        return
    fi

    curl -fsSL "https://miklakapi.github.io/$package/install.sh" | sudo bash
}

is_macos() {
    [[ "$(uname -s)" == "Darwin" ]]
}

is_ubuntu() {
    [[ -f /etc/os-release ]] && grep -q '^ID=ubuntu$' /etc/os-release
}

is_debian() {
    [[ -f /etc/os-release ]] && grep -q '^ID=debian$' /etc/os-release
}

get_linux_arch() {
    local arch=""

    arch="$(uname -m)"

    if [[ "$arch" == "x86_64" ]]; then
        echo "x86_64"
        return
    fi

    if [[ "$arch" == "aarch64" ]] || [[ "$arch" == "arm64" ]]; then
        echo "arm64"
        return
    fi
}

install_package() {
    local package="$1"

    install_packages "$package"
}

install_packages() {
    if command_exists brew; then
        install_brew_packages "$@"
        return
    fi

    if command_exists apt; then
        install_apt_packages "$@"
        return
    fi

    echo "Could not install packages. Missing supported package manager: brew or apt"
    exit 1
}

install_brew_packages() {
    local packages=()

    packages=("$@")

    if [[ "${#packages[@]}" -eq 0 ]]; then
        return
    fi

    brew install "${packages[@]}"
}

install_apt_packages() {
    local packages=()

    packages=("$@")

    if [[ "${#packages[@]}" -eq 0 ]]; then
        return
    fi

    sudo apt update
    sudo apt install -y "${packages[@]}"
}

has_zsh_block() {
    local name="$1"
    local zshrc="$HOME/.zshrc"
    local start_marker="# dotfiles $name start"

    if [[ ! -f "$zshrc" ]]; then
        return 1
    fi

    grep -Fxq "$start_marker" "$zshrc"
}

append_zsh_block() {
    local name="$1"
    local zshrc="$HOME/.zshrc"
    local start_marker="# dotfiles $name start"
    local end_marker="# dotfiles $name end"
    local temp_file=""
    local block_file=""

    touch "$zshrc"

    temp_file="$(mktemp)"
    block_file="$(mktemp)"

    {
        echo "$start_marker"
        cat
        echo "$end_marker"
    } >"$block_file"

    if has_zsh_block "$name"; then
        awk -v start_marker="$start_marker" -v end_marker="$end_marker" -v block_file="$block_file" '
            $0 == start_marker {
                while ((getline line < block_file) > 0) {
                    print line
                }

                in_block = 1
                next
            }

            $0 == end_marker {
                in_block = 0
                next
            }

            !in_block {
                print
            }
        ' "$zshrc" >"$temp_file"

        cat "$temp_file" >"$zshrc"
        rm -f "$temp_file" "$block_file"

        echo "$name updated"
        return
    fi

    {
        echo ""
        cat "$block_file"
    } >>"$zshrc"

    rm -f "$temp_file" "$block_file"

    echo "$name configured"
}

remove_zsh_block() {
    local name="$1"
    local zshrc="$HOME/.zshrc"
    local start_marker="# dotfiles $name start"
    local end_marker="# dotfiles $name end"

    if [[ ! -f "$zshrc" ]]; then
        return
    fi

    sed -i.bak "/^$start_marker$/,/^$end_marker$/d" "$zshrc"
}

remove_zsh_line() {
    local line="$1"
    local zshrc="$HOME/.zshrc"
    local temp_file=""

    if [[ ! -f "$zshrc" ]]; then
        return
    fi

    temp_file="$(mktemp)"

    grep -Fxv "$line" "$zshrc" >"$temp_file" || true

    cat "$temp_file" >"$zshrc"
    rm -f "$temp_file"
}

confirm_write() {
    local target="$1"

    mkdir -p "$(dirname "$target")"

    if [[ ! -f "$target" ]]; then
        return
    fi

    echo "File already exists:"
    echo "$target"
    ask_yes_no "Overwrite it? [y/N] "
}

ask_yes_no() {
    local question="$1"
    local default_answer="${2:-no}"
    local answer=""

    while true; do
        read -r -p "$question" answer

        if [[ -z "$answer" ]]; then
            answer="$default_answer"
        fi

        case "$answer" in
        y | Y | yes | YES)
            return 0
            ;;
        n | N | no | NO)
            return 1
            ;;
        *)
            echo "Please answer yes or no." >&2
            ;;
        esac
    done
}
