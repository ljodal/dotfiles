# Homebrew (sets PATH, HOMEBREW_PREFIX and adds completions to fpath)
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi

# Use the keychain for SSH keys
export SSH_SK_PROVIDER=/usr/lib/ssh-keychain.dylib

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
