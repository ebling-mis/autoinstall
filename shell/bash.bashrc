# /etc/bash.bashrc
# System-wide .bashrc file for interactive bash(1) shells.

# If not running interactively, don't do anything
[ -z "$PS1" ] && return

# Check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# Path
export PATH=/sbin:/usr/sbin:/usr/local/sbin:$PATH

# Aliases
alias ls='ls --classify --tabsize=0 --literal --color=auto --show-control-chars --human-readable --group-directories-first'
alias ll='ls -l'
alias grep='grep --color=auto'
alias less='less -R'
alias cleantmp='find . -name '*~' -delete'

# Configure most as man-pager if it is installed
[ -x /usr/bin/most ] && export MANPAGER=most

# Change default editor
[ -x /usr/bin/vim ] && export EDITOR=/usr/bin/vim

# 8-Bits color variables (n: normal; i: intense color; b: bold)
# See http://misc.flogisoft.com/bash/tip_colors_and_formatting
# for other colors and compatibility issues
n_grey="\033[0;30m"
i_grey="\033[0;90m"
b_grey="\033[1;30m"
n_red="\033[0;31m"
i_red="\033[0;91m"
b_red="\033[1;31m"
n_green="\033[0;32m"
i_green="\033[0;92m"
b_green="\033[1;32m"
n_yellow="\033[0;33m"
i_yellow="\033[0;93m"
b_yellow="\033[1;33m"
n_blue="\033[0;34m"
i_blue="\033[0;94m"
b_blue="\033[1;34m"
n_purple="\033[0;35m"
i_purple="\033[0;95m"
b_purple="\033[1;35m"
n_cyan="\033[0;36m"
i_cyan="\033[0;96m"
b_cyan="\033[1;36m"
n_white="\033[0;37m"
i_white="\033[0;97m"
b_white="\033[1;37m"
c_reset="\033[0m"

function is_root {
    if [ `id -u` -eq 0 ]; then
        return 0
    else
        return 1
    fi
}

# Convert CRLF to LF in a file (for Git purpose mainly, if dos2unix is not installed)
function crlf2lf {
    if [ $# -ne 1 ]; then
        echo -en "Utility that converts Windows line breaks (CRLF) to Unix (LF).\n"
        echo -en "Usage: ${b_red}crlf2lf ${b_green}file${c_reset}\n\n"
        return 1
    fi
    TMP_FILE=$(mktemp)
    tr -d '\r' < "$1" > $TMP_FILE
    mv $TMP_FILE $1
}

# Convert FLAC to MP3 CBR 320kbits/s
function flac2mp3 {
    if [ $# -lt 1 ] || ! [ -x /usr/bin/ffmpeg ]; then
        echo -en "Utility to convert FLAC file to MP3 at 320kbits/s CBR using ffmpeg.\n"
        echo -en "Usage: ${b_red}flac2mp3 ${b_green}file${c_reset}\n\n"
        return 1
    fi
    for arg in "$@"; do
        ffmpeg -i "$arg" -c:a libmp3lame -b:a 320k "${arg%.*}.mp3"
    done
}

# Show Git branch in the prompt
# See /usr/lib/git-core/git-sh-prompt
function parse_git_branch {
    local repo_info="$(git rev-parse --git-dir --short HEAD 2> /dev/null)"

    # Git not installed or not in a Git repository: return immediately
    if [ -z "$repo_info" ]; then
        return
    fi

    # Git directory
    #local git_dir="${repo_info%$'\n'*}"

    local git_branch=$(git symbolic-ref HEAD 2> /dev/null)
    if [ -n "$git_branch" ]; then
        git_ps1="${git_branch##refs/heads/}" # Branch name
    else
        git_ps1="${repo_info##*$'\n'}" # Sha-1 short
    fi

    # Check for staged but uncommited changes
    if ! git diff --cached --no-ext-diff --quiet --exit-code; then
        echo "\[${c_reset}\] [\[${n_yellow}\]${git_ps1}\[${c_reset}\]]"
        return
    # Check for unstaged changes
    elif ! git diff --no-ext-diff --quiet --exit-code; then
        echo "\[${c_reset}\] [\[${n_red}\]${git_ps1}\[${c_reset}\]]"
        return
    else
        echo "\[${c_reset}\] [\[${n_green}\]${git_ps1}\[${c_reset}\]]"
        return
    fi
}

function prompt_func() {
    local previous_return_value=$?
    # Use a different color for root
    if is_root; then
        local username="\[${b_blue}\]\u"
        # Don't store command history to disk, may be usefull for hackers
        export HISTFILESIZE=0
    else
        local username="\[${b_red}\]\u"
    fi
    # tty can't handle "intense" colors...
    case "$TERM" in
    xterm*)
        local prompt="\[${i_grey}\]\A ${username}\[${i_yellow}\]@\[${b_white}\]\h \[${i_green}\]\w$(parse_git_branch) \[${n_yellow}\]\$"
        ;;
    *)
        local prompt="\[${b_grey}\]\A ${username}\[${b_yellow}\]@\[${b_white}\]\h \[${b_green}\]\w$(parse_git_branch) \[${n_yellow}\]\$"
        ;;
    esac
    if test $previous_return_value -eq 0; then
        PS1="${prompt}>\[${c_reset}\] "
    else
        PS1="${prompt}\[${n_red}\]>\[${c_reset}\] "
    fi
}
PROMPT_COMMAND=prompt_func

# Colored GCC warnings and errors (see /etc/skel/.bashrc)
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# Commands history
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=1000

# Set umask
if is_root; then
    umask 022
else
    umask 027
fi

# Enable bash completion in interactive shells
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# If the command-not-found package is installed, use it
if [ -x /usr/lib/command-not-found -o -x /usr/share/command-not-found/command-not-found ]; then
    function command_not_found_handle {
        # check because c-n-f could've been removed in the meantime
        if [ -x /usr/lib/command-not-found ]; then
            /usr/bin/python /usr/lib/command-not-found -- "$1"
            return $?
        elif [ -x /usr/share/command-not-found/command-not-found ]; then
            /usr/bin/python /usr/share/command-not-found/command-not-found -- "$1"
            return $?
        else
            printf "%s: command not found\n" "$1" >&2
            return 127
        fi
    }
fi

