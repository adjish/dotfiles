#!/bin/sh

set -u

: "${HOME:?HOME must be set and non-empty}"

CDPATH= cd -- "$(dirname -- "$0")" || exit 1

if [ "$(id -u)" -eq 0 ]
then
  run_as_root() { "$@"; }
elif command -v sudo > /dev/null 2>&1
then
  run_as_root() { sudo "$@"; }
else
  run_as_root() { echo 'sudo: program not found!' >&2; return 1; }
fi

status=0
missing_programs=""
missing_pkgs=""
missing_aur=""

for program in conky foot mako mpd mpv newsboat sway zsh
do
  if ! command -v "${program}" > /dev/null 2>&1
  then
    missing_programs="${missing_programs} ${program}"
    echo "${program}: program not found!"
  fi
done

if command -v pacman > /dev/null 2>&1
then
  for pkg in zsh-syntax-highlighting zsh-autosuggestions zsh-history-substring-search zsh-autocomplete
  do
    if ! pacman -T "${pkg}" > /dev/null 2>&1
    then
      missing_pkgs="${missing_pkgs} ${pkg}"
      echo "${pkg}: package not installed!"
    fi
  done

  if ! command -v tofi > /dev/null 2>&1
  then
    missing_aur="${missing_aur} tofi"
    echo 'tofi: AUR package not installed!'
  fi
  if ! pacman -T autojump > /dev/null 2>&1
  then
    missing_aur="${missing_aur} autojump"
    echo 'autojump: AUR package not installed!'
  fi
fi

if [ -n "${missing_programs}${missing_pkgs}${missing_aur}" ]
then
  if command -v pacman > /dev/null 2>&1
  then
    while printf '\nInstall missing packages? [Y/n]: '; do
      read -r answer || exit 1

      case "${answer}" in
        ''|[Yy]|[Yy][Ee][Ss])
          if [ -n "${missing_programs}${missing_pkgs}" ]
          then
            run_as_root pacman --noconfirm -S --needed ${missing_programs} ${missing_pkgs} || {
              echo 'warning: package installation failed' >&2
              status=1
            }
          fi

          if [ -n "${missing_aur}" ]
          then
            if command -v yay > /dev/null 2>&1
            then
              yay --noconfirm -S --needed ${missing_aur} || {
                echo "warning: AUR installation failed for:${missing_aur}" >&2
                status=1
              }
            else
              echo "warning: yay not found; install AUR packages manually:${missing_aur}" >&2
              status=1
            fi
          fi

          break
          ;;
        [Nn]|[Nn][Oo])
          break
          ;;
        *)
          echo 'Please answer "y" or "n".'
          ;;
      esac
    done
  else
    echo 'pacman: program not found!'
  fi

  printf '\n'
fi

printf 'Installing config files...\n'

mkdir -p "${HOME}/.config" || {
  echo 'warning: failed to create ~/.config' >&2
  status=1
}

for directory in conky foot mako mpd mpv newsboat sway tofi zsh
do
  if command -v "${directory}" > /dev/null 2>&1
  then
    cp -Ri "${directory}" "${HOME}/.config/" || {
      echo "warning: ${directory} config not copied" >&2
      status=1
    }
  else
    case "${missing_programs}${missing_aur}" in
      *"${directory}"*)
        ;;
      *)
        echo "${directory}: program not found!"
        ;;
    esac
  fi
done

if command -v pacman > /dev/null 2>&1
then
  run_as_root cp --backup=numbered pacman/pacman.conf /etc/pacman.conf || {
    echo 'warning: pacman.conf not copied' >&2
    status=1
  }
  run_as_root cp -Ri pacman/pacman.d /etc/ || {
    echo 'warning: pacman.d not copied' >&2
    status=1
  }
fi

zshenv_line='export ZDOTDIR="${HOME}/.config/zsh"'

if [ -f "${HOME}/.config/zsh/.zshrc" ] &&
  ! grep -qxF -- "$zshenv_line" "${HOME}/.zshenv" 2>/dev/null
then
  if [ -s "${HOME}/.zshenv" ] &&
    [ -n "$(tail -c 1 "${HOME}/.zshenv")" ]
  then
    printf '\n%s\n' "$zshenv_line" >> "${HOME}/.zshenv"
  else
    printf '%s\n' "$zshenv_line" >> "${HOME}/.zshenv"
  fi || {
    echo 'warning: failed to update ~/.zshenv' >&2
    status=1
  }
fi

if command -v yay > /dev/null 2>&1
then
  yay --save --answerdiff None --answerclean None --version > /dev/null || {
    echo 'warning: failed to save yay configuration' >&2
    status=1
  }
fi

mkdir -p "${HOME}/Pictures/Screenshots" || {
  echo 'warning: failed to create ~/Pictures/Screenshots' >&2
  status=1
}

exit "${status}"
