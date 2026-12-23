for file in \
  ~/.config/zsh/.variables \
  ~/.config/zsh/.options \
  /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh \
  ~/.config/zsh/.aliases \
  ~/.config/zsh/.functions \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh \
  /etc/profile.d/autojump.sh \
  ~/.config/zsh/.keybindings \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
  [[ -f "${file}" && -r "${file}" ]] && . "${file}"
done
