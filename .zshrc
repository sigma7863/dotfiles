# Add deno completions to search path
if [[ ":$FPATH:" != *":/Users/sigma7863/completions:"* ]]; then export FPATH="/Users/sigma7863/completions:$FPATH"; fi
# add to ~/.zshrc
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH=$HOME/.progate/bin:$PATH
export PATH=/usr/local/mysql/bin:$PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.azure/bin:$PATH"

# Added by Windsurf
export PATH="/Users/sigma7863/.codeium/windsurf/bin:$PATH"

. "/Users/sigma7863/.deno/env"
# Initialize zsh completions (added by deno install script)
autoload -Uz compinit
compinit
# moonbit
export PATH="$HOME/.moon/bin:$PATH"

# pnpm
export PNPM_HOME="/Users/sigma7863/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
