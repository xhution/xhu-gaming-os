# xhu gaming OS – terminalen: prompt, smarta inställningar och genvägar (bara interaktiv bash)
[ -n "$BASH_VERSION" ] && [ -n "$PS1" ] || return 0
[ -n "$XHU_TERMINAL_OFF" ] && return 0

# --- Smart historik: delas mellan alla flikar, sparas direkt, inga dubbletter
shopt -s histappend
HISTSIZE=20000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '

# --- Smidigare navigering
shopt -s autocd cdspell dirspell checkwinsize globstar 2>/dev/null

# --- Smart komplettering och historiksökning (pil upp/ned söker på det du börjat skriva)
bind 'set completion-ignore-case on'          2>/dev/null
bind 'set show-all-if-ambiguous on'           2>/dev/null
bind 'set colored-stats on'                   2>/dev/null
bind 'set colored-completion-prefix on'       2>/dev/null
bind 'set mark-symlinked-directories on'      2>/dev/null
bind '"\e[A": history-search-backward'        2>/dev/null
bind '"\e[B": history-search-forward'         2>/dev/null

# --- Färger i ls/grep
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh'
alias la='ls -lhA'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

# --- xhu-genvägar
alias uppdatera='xhu-updater'
alias portal='xhu-portal'
alias ai-start='xhu-ai-start'
alias ai-stop='xhu-ai-stop'
alias inspelning='xhu-capture-setup'
alias spellogg='journalctl --user -u xhu-gamewatch -f'
alias rensa='clear'
alias status='xhu-status -w'

mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

xhu-hjalp() {
  local G=$'\e[38;2;191;255;0m' W=$'\e[1;97m' D=$'\e[38;2;150;150;150m' N=$'\e[0m'
  cat <<HELP

${G}xhu terminal${N} – snabbguide

${W}Flikar och fönster${N}
  ${G}Ctrl+Shift+T${N}     ny flik              ${G}Ctrl+Shift+W${N}  stäng flik
  ${G}Shift+→ / ←${N}      byt flik             ${G}Ctrl+Shift+N${N}  nytt fönster
  ${G}Ctrl+(${N}           dela vänster/höger   ${G}Ctrl+)${N}        dela upp/ned
  Plus-knappen i flikraden öppnar en ny flik, mittenklick stänger en.

${W}Text${N}
  ${G}Ctrl+Shift+C / V${N} kopiera / klistra in ${G}Ctrl+Shift+F${N}  sök i texten
  ${G}Ctrl+R${N}           sök bland allt du skrivit
  ${G}↑ / ↓${N}            bläddra bland kommandon som börjar likadant
  ${G}Tab${N}              fyll i namn (stora/små bokstäver spelar ingen roll)
  Länkar går att klicka direkt.

${W}xhu-kommandon${N}
  ${G}uppdatera${N}   xhu Updater          ${G}portal${N}      xhu Portal
  ${G}ai-start${N}    starta lokal AI      ${G}ai-stop${N}     stäng av AI
  ${G}inspelning${N}  inspelning/stream    ${G}spellogg${N}    följ spelvakten
  ${G}status${N}      live-status (AI, spelvakt, inspelning)
  ${G}Meta+Alt+K${N}  markera ett eget klipp mitt i spelet
  ${G}xhu-toggle${N}  slå på/av spelvakt, autoklipp m.m.
  ${G}ll / la${N}     lista filer          ${G}mkcd namn${N}   skapa mapp och gå in
  ${D}Skriv bara ett mappnamn för att gå in i den.${N}

HELP
}

# --- Prompt i xhu-färger + delad historik mellan flikar
XHU_ACC="$(cat "$HOME/.config/xhu/accent" 2>/dev/null)"; XHU_ACC="${XHU_ACC:-191;255;0}"
__xhu_prompt() {
  local s=$?
  history -a; history -n
  local G="\[\e[38;2;${XHU_ACC}m\]" W='\[\e[1;97m\]' D='\[\e[38;2;140;140;140m\]' R='\[\e[38;2;255;85;85m\]' N='\[\e[0m\]'
  local box="" err=""
  [ -f /run/.containerenv ] && box=" ${D}[box]${N}"
  local arrow="${G}❯${N}"
  if [ $s -ne 0 ]; then arrow="${R}❯${N}"; err=" ${R}✗ $s${N}"; fi
  PS1="${G}xhu${N} ${W}\u${N}${D}@\h${N}${box} ${G}\w${N}${err}\n${arrow} "
  printf '\e]0;%s\a' "${PWD/#$HOME/\~}"   # fliknamn = mappen du står i
}
PROMPT_COMMAND="__xhu_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"

# --- Kort tips första gången per dag
__xhu_tip="$HOME/.cache/xhu-terminal-tip"
if [ "$(cat "$__xhu_tip" 2>/dev/null)" != "$(date +%F)" ]; then
  mkdir -p "$HOME/.cache" && date +%F > "$__xhu_tip"
  printf '\e[38;2;150;150;150mSkriv \e[38;2;191;255;0mxhu-hjalp\e[38;2;150;150;150m för flikar, genvägar och kortkommandon.\e[0m\n'
fi
unset __xhu_tip
