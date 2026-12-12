set -e EDITOR
set -U -x EDITOR nvim

set -e VAULT_ADDR
set -U -x VAULT_ADDR https://vault.int.wahlberger.dev

set -U PYTHONPATH /opt/homebrew/lib/python3.10/site-packages

set -gx PY_COLORS 1

set -gx LANG en_US.UTF-8

# Catppuccin Macchiato (github.com/catppuccin/fzf), bg left to the terminal
set -gx FZF_DEFAULT_OPTS "\
--color=bg+:#363A4F,bg:-1,spinner:#F4DBD6,hl:#ED8796 \
--color=fg:#CAD3F5,header:#ED8796,info:#C6A0F6,pointer:#F4DBD6 \
--color=marker:#B7BDF8,fg+:#CAD3F5,prompt:#C6A0F6,hl+:#ED8796 \
--color=selected-bg:#494D64 \
--color=border:#6E738D,label:#CAD3F5"
set -gx _ZO_FZF_OPTS $FZF_DEFAULT_OPTS

set -Ux nvm_default_version v18.11.0

set -gx fish_config_type "private"

set -gx LINUX_REPO $HOME/Projekt/development/embedded/linux
set -gx UBOOT_REPO $HOME/Projekt/development/embedded/u-boot
set fish_greeting
