# xhu gaming OS – delade funktioner för AI-installationen (används av xhu-ai-setup och xhu-claude-code-setup)

has_gui() { command -v kdialog >/dev/null && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; }

# Sätter GPU (nvidia/amd/cpu) och VRAM (GB, 0 = okänt/inget)
detect_gpu() {
  GPU="cpu"; VRAM=0
  local cards
  cards=$(lspci | grep -Ei 'vga|display|3d controller')
  if echo "$cards" | grep -qi nvidia; then
    GPU="nvidia"
    if command -v nvidia-smi >/dev/null; then
      local mib
      mib=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -n 1 | tr -dc '0-9')
      [ -n "$mib" ] && VRAM=$(( (mib + 512) / 1024 ))
    fi
  elif echo "$cards" | grep -qiE 'advanced micro devices|\[amd|radeon'; then
    GPU="amd"
    local f b g
    for f in /sys/class/drm/card*/device/mem_info_vram_total; do
      [ -r "$f" ] || continue
      b=$(cat "$f"); g=$(( (b + 536870912) / 1073741824 ))
      [ "$g" -gt "$VRAM" ] && VRAM=$g
    done
    # AMD-AI (ROCm) kräver /dev/kfd – saknas den kör vi på processorn
    [ -e /dev/kfd ] || { GPU="cpu"; VRAM=0; }
  fi
  # Manuellt val: XHU_GPU=cpu|nvidia|amd
  if [ -n "${XHU_GPU:-}" ]; then GPU="$XHU_GPU"; [ "$GPU" = "cpu" ] && VRAM=0; fi
  return 0
}

gpu_name() {
  local n=""
  if [ "$GPU" = "nvidia" ] && command -v nvidia-smi >/dev/null; then
    n=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null | head -n 1)
  fi
  if [ -z "$n" ]; then
    n=$(lspci | grep -Ei 'vga|display|3d' | head -n 1 | sed -E 's/^[^:]*: [^:]*: //; s/ \(rev [0-9a-f]+\)$//')
  fi
  echo "${n:-Okänt grafikkort}"
}

gpu_label() {
  if [ "$VRAM" -eq 0 ]; then
    echo "inget grafikkort för AI – körs på processorn"
  else
    echo "$GPU-grafikkort med $VRAM GB grafikminne"
  fi
}

# Får en modell på X GB plats helt på grafikkortet?
fits() {
  local size=$1
  if [ "$VRAM" -eq 0 ]; then [ "$size" -le 3 ]; else [ $((size + 2)) -le "$VRAM" ]; fi
}

# pick_models "Titel" "Text" "tagg|GB|beskrivning" ...
# Skriver ut valda taggar (mellanslag emellan). Förväljer den största som får plats.
pick_models() {
  local title=$1 text=$2; shift 2
  local item tag size desc best="" first=""
  for item in "$@"; do
    IFS='|' read -r tag size desc <<<"$item"
    [ -z "$first" ] && first=$tag
    fits "$size" && best=$tag
  done
  [ -z "$best" ] && best=$first

  if ! has_gui || [ "${XHU_FORCE_TEXT:-0}" = "1" ]; then echo "$best"; return 0; fi

  local args=() state mark
  for item in "$@"; do
    IFS='|' read -r tag size desc <<<"$item"
    if fits "$size"; then mark="✓ passar din dator"; else mark="⚠ för stor – går långsamt"; fi
    state=off; [ "$tag" = "$best" ] && state=on
    args+=("$tag" "$tag – $desc (ca $size GB)  $mark" "$state")
  done
  local out
  out=$(kdialog --title "$title" --checklist "$text" "${args[@]}") || return 1
  eval "set -- $out"
  [ "$#" -eq 0 ] && return 1
  echo "$*"
}

model_size() { # storlek (GB) för en tagg ur listan "tagg|GB|…"
  local want=$1; shift
  local item tag size desc
  for item in "$@"; do
    IFS='|' read -r tag size desc <<<"$item"
    [ "$tag" = "$want" ] && { echo "$size"; return; }
  done
  echo 99
}

wait_for() { # wait_for URL SEKUNDER
  local i
  for i in $(seq 1 $(( $2 / 2 ))); do
    curl -fs "$1" >/dev/null && return 0
    sleep 2
  done
  return 1
}

CHAT_MODEL_LIST=(
  "llama3.2:3b|2|liten och snabb"
  "qwen3:8b|5|mellan, smart allround"
  "gemma3:12b|8|stor, bra allround"
  "gpt-oss:20b|14|mycket stor, resonerar bra"
  "qwen3:30b|19|störst, bäst svar"
)

CODE_MODEL_LIST=(
  "qwen3:8b|5|liten, klarar enkla uppgifter"
  "gpt-oss:20b|14|mellan, bra på kod"
  "qwen3-coder:30b|19|stor, bäst på kod"
)
