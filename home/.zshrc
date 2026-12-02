# Enable completions from zsh-completions (HOMEBREW_PREFIX is set in .zprofile)
fpath=($HOMEBREW_PREFIX/share/zsh-completions $fpath)

autoload -Uz compinit && compinit

export EDITOR=nvim

# Aliases
alias ll='ls -lG'
alias la='ls -AlG'

# Add local bin files to path
export PATH="$HOME/.bin:$HOME/.local/bin:$PATH"

# Enable direnv
if command -v direnv > /dev/null; then
    eval "$(direnv hook zsh)"
fi

#
# Python setup
#

export PIP_REQUIRE_VIRTUALENV=true

#
# Customize the prompt
#

# Customize the prompt to show the current branch
autoload -Uz vcs_info
precmd_vcs_info() { vcs_info }
precmd_functions+=( precmd_vcs_info )
setopt prompt_subst
PROMPT='%F{magenta}%3~%f → '
RPROMPT='${vcs_info_msg_0_}'
zstyle ':vcs_info:git:*' formats '(%F{green}%b%f)'

export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

#
# Other stuff
#

# Alias for less with synatx highlighting
alias lessh='LESSOPEN="| src-hilite-lesspipe.sh %s" less -mR '

# Add libpq (psql etc.) to path
export PATH="$HOMEBREW_PREFIX/opt/libpq/bin:$PATH"

if command -v thefuck > /dev/null; then
    eval $(thefuck --alias)
fi

# Completions for uv
if command -v uv > /dev/null; then
    eval "$(uv generate-shell-completion zsh)"
fi

# Completions for idf.py. export.sh sets this up as well, but shell functions
# do not survive direnv. Instead, load it on the first <tab> from whatever
# ESP-IDF version direnv has activated.
_idf_py() {
    (( $+commands[idf.py] )) || return 1

    if [[ -z $_idf_py_real ]]; then
        eval "$(env _IDF.PY_COMPLETE=zsh_source idf.py)"
        # The eval registered its own function for idf.py. Remember it and
        # put this one back.
        [[ $_comps[idf.py] == _idf_py ]] && return 1
        _idf_py_real=$_comps[idf.py]
        compdef _idf_py idf.py
    fi

    $_idf_py_real "$@"

    # "build" is an alias for "all", and idf.py does not list aliases
    if [[ $words[CURRENT] != -* ]]; then
        local -a aliases=('build:Alias for all. Build the project.')
        _describe -V unsorted aliases
    fi
}
compdef _idf_py idf.py

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/google-cloud-sdk/path.zsh.inc"; fi

# The next line enables shell command completion for gcloud.
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/google-cloud-sdk/completion.zsh.inc"; fi

# setup-venv <version>
function setup-venv {
    readonly version=${1:?"Python version must be specified"}

    uv venv --python "$version"
    echo 'load_prefix "$(pwd)/.venv/"\nexport VIRTUAL_ENV="$(pwd)/.venv/"' >> .envrc
    direnv allow .
}
