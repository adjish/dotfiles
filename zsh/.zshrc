for file in \
  ~/.config/zsh/.variables \
  ~/.config/zsh/.aliases \
  ~/.config/zsh/.options \
  ~/.config/zsh/.keybindings \
  ~/.config/zsh/.functions \
  /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh \
  /etc/profile.d/autojump.sh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
  [[ -f "${file}" && -r "${file}" ]] && . "${file}"
done
