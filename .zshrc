if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"

export EDITOR='code --wait'
export VISUAL="$EDITOR"

ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

alias ls="exa -l"

case " ${FZF_DEFAULT_OPTS-} " in
  *" --color="*) ;;
  *) export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:+$FZF_DEFAULT_OPTS }--color=base16" ;;
esac

export GLAMOUR_STYLE="$HOME/.cache/wal/colors-glamour.json"

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

fastfetch_ws_if_first() {
  command -v hyprctl >/dev/null 2>&1 || return
  command -v jq >/dev/null 2>&1 || return

  [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || return

  local ws
  ws=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id' 2>/dev/null) || return
  [[ -z "$ws" || "$ws" == "null" ]] && return

  local kitty_pid
  kitty_pid=$(ps -o ppid= -p $$ --no-headers 2>/dev/null | tr -d ' ') || return
  [[ -z "$kitty_pid" ]] && return

  local others
  others=$(hyprctl clients -j 2>/dev/null \
    | jq --argjson ws "$ws" --argjson pid "$kitty_pid" '
      [ .[]
        | select(.class == "kitty" and .workspace.id == $ws and .pid != $pid)
      ]
      | length
    ' 2>/dev/null) || return

  if [ "${others:-0}" -eq 0 ]; then
  fi
}

autoload -Uz add-zsh-hook

run_fastfetch_once() {
  add-zsh-hook -d precmd run_fastfetch_once
}

typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

alias cls='clear'
alias pussy='fzf'
alias matrix='unimatrix -n -s 96 -l 'o''

export PATH="$HOME/.local/bin:$PATH"
path=( ${path[@]:A} )
typeset -U path PATH

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

[[ -f ~/.config/p10k/diego-theme.zsh ]] && source ~/.config/p10k/diego-theme.zsh

poke_theme_pick() {
  emulate -L zsh
  REPLY=""
  local tipo=${1:-gif}
  local rank="$HOME/.cache/pokepalette/rank-${tipo}.txt"
  local wal="$HOME/.cache/wal/colors.json"

  local estado="$HOME/.config/poke-theme/state"
  [[ -r $estado && $(<$estado) == off ]] && return 1

  if [[ ! -s $rank || ( -f $wal && $wal -nt $rank ) ]]; then
    [[ -s $HOME/.cache/pokepalette/sprites.tsv ]] && \
      (poke-theme rank -q >/dev/null 2>&1 &) 2>/dev/null
    [[ -s $rank ]] || return 1
  fi

  local -a mejores=("${(@f)$(<$rank)}")
  (( ${#mejores} )) || return 1
  local n=$(( ${#mejores} < 40 ? ${#mejores} : 40 ))
  local a=$(( RANDOM % n )) b=$(( RANDOM % n ))
  local i=$(( (a < b ? a : b) + 1 ))
  [[ -f ${mejores[i]} ]] || return 1
  REPLY=${mejores[i]}
}

pokefetch() {
  if [[ -n "$KITTY_WINDOW_ID" ]]; then
    python3 -c '
import fcntl, struct, termios, time
for _ in range(30):
    try:
        _, _, xp, yp = struct.unpack("HHHH", fcntl.ioctl(1, termios.TIOCGWINSZ, b"\x00"*8))
        if xp > 0 and yp > 0:
            break
    except Exception:
        pass
    time.sleep(0.02)
' 2>/dev/null
  fi
  command fastfetch --config /home/stepanida/.config/fastfetch/config.jsonc
}

pokeanim() {
  emulate -L zsh
  local dir="$HOME/.cache/pokeanim"
  local -a gifs=("$dir"/*.gif(N))
  if (( ! ${#gifs} )); then
    print -- "$(. "$HOME/.config/hypr/scripts/lang.sh" 2>/dev/null || tr_() { printf '%s' "$1"; }
               tr_ "No hay animados en cache todavia (se estan descargando)." "No animated sprites cached yet (downloading).")"
    return 1
  fi
  local gif=${gifs[RANDOM % ${#gifs} + 1]}
  if command -v kitten >/dev/null 2>&1; then
    local play="$gif"
    if command -v magick >/dev/null 2>&1; then
      local tmp="${dir}/.play.gif"
      magick "$gif" -coalesce -filter point -resize 500% "$tmp" 2>/dev/null && play="$tmp"
    fi
    kitten icat --loop -1 "$play"
  elif command -v chafa >/dev/null 2>&1; then
    chafa --symbols all --size 44x44 "$gif"
  fi
}

pokefa() {
  emulate -L zsh
  local adir="$HOME/.cache/pokeanim"
  local -a gifs=("$adir"/*.gif(N))
  (( ${#gifs} )) || { print -- "$(. "$HOME/.config/hypr/scripts/lang.sh" 2>/dev/null || tr_() { printf '%s' "$1"; }
                                    tr_ "no hay gifs" "No GIFs")"; return 1; }
  command -v kitten >/dev/null 2>&1 || { print -- "no kitten"; return 1; }
  local gif=${gifs[RANDOM % ${#gifs} + 1]} play="$gif"
  if command -v magick >/dev/null 2>&1; then
    local tmp="$adir/.play.gif"
    magick "$gif" -coalesce -filter point -resize 320x260 "$tmp" 2>/dev/null && play="$tmp"
  fi
  local -a il=("${(@f)$(fastfetch --logo none 2>/dev/null)}")
  local n=${#il}
  local W=26 gap=4 H=$n
  local pos row
  printf "\033[6n"
  read -s -t 1 -d R pos 2>/dev/null
  pos=${pos##*\[}; row=${pos%%;*}
  [[ $row == <-> ]] || row=1
  kitten icat --align left --place ${W}x${H}@0x$((row-1)) "$play" 2>/dev/null
  local r=$row ln
  for ln in "${il[@]}"; do
    printf "\033[%d;%dH%s" $r $((W+gap+1)) "$ln"
    (( r++ ))
  done
  printf "\033[%d;1H" $(( row + H ))   # cursor below -> clean prompt
}

eval "$(zoxide init zsh)"        # z <dir> = smart jump; zi = with fzf

for _cred in "$HOME"/.config/environment.d/*.conf(N); do
  [ -r "$_cred" ] || continue
  set -a
  . "$_cred"
  set +a
done
unset _cred

[ -r /opt/miniconda3/etc/profile.d/conda.sh ] && . /opt/miniconda3/etc/profile.d/conda.sh

export PATH=/home/stepanida/.opencode/bin:$PATH
alias rice="cd ~/.config && opencode"
alias rice-save="git -C ~/pocket-dots add -A && git -C ~/pocket-dots commit -m"

msgvid() {
  local src="${1:-$(ls -t ~/Videos/Kooha/* 2>/dev/null | head -n 1)}"
  [ -z "$src" ] && echo "Không tìm thấy video trong ~/Videos/Kooha" && return 1
  local out="${src%.*}_messenger.mp4"
  ffmpeg -y -i "$src" -c:v libx264 -pix_fmt yuv420p -crf 23 -preset fast -c:a aac -b:a 128k -movflags +faststart "$out" && \
  echo "Đã xuất xong: $out"
}
alias ff='fastfetch'
