# xhu gaming OS – terminalprompt i xhu-färger (bara interaktiv bash)
if [ -n "$BASH_VERSION" ] && [ -n "$PS1" ] && [ -z "$XHU_PROMPT_OFF" ]; then
  __xhu_prompt() {
    local s=$?
    local G='\[\e[38;2;191;255;0m\]' W='\[\e[1;97m\]' D='\[\e[38;2;140;140;140m\]' R='\[\e[38;2;255;85;85m\]' N='\[\e[0m\]'
    local box=""
    [ -f /run/.containerenv ] && box=" ${D}[box]${N}"
    local arrow="${G}❯${N}"; [ $s -ne 0 ] && arrow="${R}❯${N}"
    PS1="${G}xhu${N} ${W}\u${N}${D}@\h${N}${box} ${G}\w${N}\n${arrow} "
  }
  PROMPT_COMMAND="__xhu_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
