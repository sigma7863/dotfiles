
# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh"

# Add deno completions to search path
if [[ ":$FPATH:" != *":$HOME/completions:"* ]]; then export FPATH="$HOME/completions:$FPATH"; fi
# add to ~/.zshrc
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH=$HOME/.progate/bin:$PATH
export PATH=/usr/local/mysql/bin:$PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.azure/bin:$PATH"

# Added by Windsurf
export PATH="$HOME/.codeium/windsurf/bin:$PATH"

. "$HOME/.deno/env"
# Initialize zsh completions (added by deno install script)
autoload -Uz compinit
compinit
# moonbit
export PATH="$HOME/.moon/bin:$PATH"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# Added by Windsurf
export PATH="$HOME/.codeium/windsurf/bin:$PATH"
export PATH="$PATH:$HOME/Library/Caches/.wasm-pack/.wasm-bindgen-cargo-install-0.2.108/bin"

# >>> gist-command-logger >>>
typeset -g __gcl_last_cmd=""
typeset -g __gcl_started_at=""

autoload -Uz add-zsh-hook

__gcl_preexec() {
  __gcl_last_cmd="$1"
  __gcl_started_at="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}

__gcl_precmd() {
  local ec=$?
  if [[ -z "$__gcl_last_cmd" ]]; then
    return
  fi

  GCL_HOOK_COMMAND="$__gcl_last_cmd" \
  GCL_HOOK_STARTED_AT="$__gcl_started_at" \
  gist-command-logger record-finish --shell zsh --exit-code "$ec" >/dev/null 2>&1

  __gcl_last_cmd=""
  __gcl_started_at=""
}

add-zsh-hook preexec __gcl_preexec
add-zsh-hook precmd __gcl_precmd
# <<< gist-command-logger <<<
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"

# Android
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Entire CLI shell completion
autoload -Uz compinit && compinit && source <(entire completion zsh)

# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

. "$HOME/.local/bin/env"

# Qwen Code PATH block begin
export PATH='$HOME/.local/bin':$PATH
# Qwen Code PATH block end

# mimocode
export PATH=$HOME/.mimocode/bin:$PATH

# kimi-code
export PATH="$HOME/.kimi-code/bin:$PATH"

export PATH="$HOME/.revyl/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<

# OpenClaw Completion
[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && source "$HOME/.openclaw/completions/openclaw.zsh"

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

export PATH=$PATH:$HOME/.spicetify

# >>> open-knowledge cli >>>
# ! Contents within this block are managed by OpenKnowledge. Do not edit.
# ! Delete this whole block to opt out — OpenKnowledge will not re-add it.
[ -f "$HOME/.ok/env.sh" ] && . "$HOME/.ok/env.sh"
# <<< open-knowledge cli <<<


# Added by Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

# >>> sigma (added 2026-10-15) >>>
# ディスクが30GBを切るしたときだけプロンプトに短い警告を出す。
# 1) ディスクが30GBを切ったときだけプロンプトに警告
# 2) PATH の重複と死んだエントリを整理（71件 -> 29件、解決可能なコマンドは増減ゼロ）
# 不要になったらこのブロックを消すだけ。中身は ~/.sigma/{prompt,path-clean}.zsh
[ -f "$HOME/.sigma/prompt.zsh" ] && source "$HOME/.sigma/prompt.zsh"
[ -f "$HOME/.sigma/path-clean.zsh" ] && source "$HOME/.sigma/path-clean.zsh"
# <<< sigma <<<
export TINYFISH_API_KEY="REDACTED_SET_LOCALLY"

# >>> tinsel-alpha (added 2026-12-07) >>>
# Tinsel Alpha: ✦プロンプトと tinsel-* 関数。不要ならこのブロックを消すだけ。中身は ~/tinsel-alpha/shell/tinsel.zsh
[ -f "$HOME/tinsel-alpha/shell/tinsel.zsh" ] && source "$HOME/tinsel-alpha/shell/tinsel.zsh"
# <<< tinsel-alpha <<<
