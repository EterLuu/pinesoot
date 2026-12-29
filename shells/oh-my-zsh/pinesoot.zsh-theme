# Pinesoot 松烟 · generated from palette.json, do not edit by hand
# oh-my-zsh 提示符：路径、git 分支，出错时箭头变红
# 用法：放进 $ZSH_CUSTOM/themes/，然后设置 ZSH_THEME="pinesoot"

_pinesoot_context() {
  [[ -n "$SSH_CONNECTION" || "$EUID" -eq 0 ]] && print -n '%(!.%F{red}.%F{8})%n@%m%f '
}
_pinesoot_venv() {
  [[ -n "$VIRTUAL_ENV" ]] && print -n "%F{8}(${VIRTUAL_ENV:t})%f "
}

PROMPT='$(_pinesoot_context)$(_pinesoot_venv)%F{cyan}%~%f$(git_prompt_info)
%(?.%F{green}.%F{red})❯%f '

ZSH_THEME_GIT_PROMPT_PREFIX=' %F{magenta}'
ZSH_THEME_GIT_PROMPT_SUFFIX='%f'
ZSH_THEME_GIT_PROMPT_DIRTY=' %F{yellow}●'
ZSH_THEME_GIT_PROMPT_CLEAN=''
VIRTUAL_ENV_DISABLE_PROMPT=1
