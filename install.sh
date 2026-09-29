#!/bin/sh

set -e

success() {
  echo "$(tput setaf 2)$*$(tput setaf 9) "
}

warning() {
  echo "$(tput setaf 3)$*$(tput setaf 9)"
}

error() {
  echo "$(tput setaf 1)$*$(tput setaf 9)"
}

symlink() {
  local origin=$1 destination=$2
  ln -s "$origin" "$destination"
  success "🔗 symlinking ~/.$origin"
}

install_dotfiles() {
  # List of dotfiles to symlink (explicit is better than glob patterns)
  dotfiles="ctags gitconfig gitignore tmux.conf vimrc"

  for file in $dotfiles; do
    destination="$HOME/.$file"
    if [ -f "$destination" ] || [ -d "$destination" ] || [ -L "$destination" ]; then
      warning "⚠️  ~/.$file already exists. Override? [y]es [n]o [q]uit"
      read response

      case "$response" in
        Y | y )
          rm -rf "$destination"
          symlink "$(pwd -P)/$file" "$destination"
          ;;
        N | n )
          success "🆗 skipped $file"
          continue
          ;;
        Q | q )
          error "☠️  exiting now ☠️"
          exit 0
          ;;
      esac
    else
      symlink "$(pwd -P)/$file" "$destination"
    fi
  done

  # Handle directories that need special treatment
  for dir in bin git_template vim; do
    destination="$HOME/.$dir"
    if [ -e "$destination" ]; then
      warning "⚠️  ~/.$dir already exists. Override? [y]es [n]o [q]uit"
      read response

      case "$response" in
        Y | y )
          rm -rf "$destination"
          symlink "$(pwd -P)/$dir" "$destination"
          ;;
        N | n )
          success "🆗 skipped $dir"
          continue
          ;;
        Q | q )
          error "☠️  exiting now ☠️"
          exit 0
          ;;
      esac
    else
      symlink "$(pwd -P)/$dir" "$destination"
    fi
  done

  # Handle XDG Base Directory subdirectories (create ~/.config if needed)
  mkdir -p "$HOME/.config"

  for config_dir in config/*; do
    [ -d "$config_dir" ] || continue
    dirname=$(basename "$config_dir")
    destination="$HOME/.config/$dirname"

    if [ -e "$destination" ]; then
      warning "⚠️  ~/.config/$dirname already exists. Override? [y]es [n]o [q]uit"
      read response

      case "$response" in
        Y | y )
          rm -rf "$destination"
          ln -s "$(pwd -P)/$config_dir" "$destination"
          success "🔗 symlinking ~/.config/$dirname"
          ;;
        N | n )
          success "🆗 skipped $dirname"
          continue
          ;;
        Q | q )
          error "☠️  exiting now ☠️"
          exit 0
          ;;
      esac
    else
      ln -s "$(pwd -P)/$config_dir" "$destination"
      success "🔗 symlinking ~/.config/$dirname"
    fi
  done
}

install_packages() {
  if [ "$(uname)" = 'Darwin' ]; then
    if ! command -v brew > /dev/null; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    eval "$(/opt/homebrew/bin/brew shellenv)"
    brew bundle
  elif command -v apt-get > /dev/null; then
    sudo apt-get update
    xargs sudo apt-get install -y < linux-packages

    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"

    if ! command -v mise > /dev/null; then
      curl -fsSL https://mise.run | sh
    fi
    export PATH="$HOME/.local/bin:$PATH"
  else
    warning "⚠️  unsupported platform, skipping packages"
  fi
}

install_fish_plugins() {
  if ! command -v fish > /dev/null; then
    warning "⚠️  fish not found, skipping Fish plugins"
    return
  fi

  if ! fish -c "functions -q fisher"; then
    fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
  fi

  fish -c "fisher update"
}

install_js() {
  if ! command -v node > /dev/null; then
    mise use --global node@lts
  fi
}

configure_vim() {
  if [ ! -f ~/.vim/autoload/plug.vim ]; then
    curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  fi

  # open Vim, install plugins, then close Vim (exit Vim-Plug window, then Vim)
  vim +PlugInstall +exit +exit
}

success "🏗️ symlinking dotfiles"
install_dotfiles

success "🏗️ installing packages"
install_packages

success "🏗️ installing Fish plugins"
install_fish_plugins

success "🏗️ installing JavaScript"
install_js

success "🏗️ configuring Vim"
configure_vim

success "🎉🎉🎉 all done 🎉🎉🎉"
success "Run 'exec fish' to load the new config"
