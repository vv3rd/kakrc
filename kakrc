try %{
    rename-session %sh{
        dir="$(git rev-parse --show-toplevel || pwd)"
        echo $(basename $dir)
    }
}
 
# eval %sh{ kak-tree-sitter -kds --init $kak_session  }
colorscheme my

set-option global startup_info_version 20260412


hook global FocusOut .* %{ write-all }

enable-auto-pairs

# TODO: need to configure
# eval %sh{ kak-tree-sitter -dks --init $kak_session }

# Width of a tab
set-option global tabstop 4

# Indent with 4 spaces
set-option global indentwidth 4

# Always keep 3 line and 10 columns displayed around the cursor
set-option global scrolloff 3,10

# Display line numbers
add-highlighter global/ number-lines -hlcursor -relative

# Highlight trailing whitespace
# add-highlighter global/ regex \h+$ 0:Error

# Softwrap long lines
declare-option bool softwrap false
hook global BufSetOption softwrap=true %{
    add-highlighter global/ wrap -word -indent -marker "↳"
}
hook global BufSetOption softwrap=false %{
    remove-highlighter global/wrap_-word_-indent_-marker_↳
}
define-command softwrap-enable %{ set-option buffer softwrap true }
define-command softwrap-disable %{ set-option buffer softwrap false }

# Clipboard management mappings
define-command copy-to-system %{
    nop %sh{
        printf %s "$kak_selections" | setsid -f wl-copy >/dev/null 2>&1
    }
}
map -docstring "yank into system clipboard" global user y ":copy-to-system<ret>"
map -docstring "paste the clipboard"        global user p "<a-!> wl-paste<ret>"


# Commenting

map global normal "<c-/>" ":comment-line<ret>" -docstring "toggle line comments for selection"
map global normal "<c-?>" ":comment-block<ret>" -docstring "toggle block comments for selection"

# Window mode for quick exiting
declare-user-mode win
map -docstring "window mode" global user w ":enter-user-mode win<ret>"
map -docstring "quit"        global win q ":quit<ret>"
map -docstring "force quit"  global win Q ":quit!<ret>"


# Broot as file explorer
map -docstring "open file explorer" global user e ":file-tree<ret>"

define-command file-tree -params 0 -docstring "launch file explorer" %{
    set-option local termcmd "footclient --title='idetree:%val{session}' sh -c"
    evaluate-commands %sh{
        FileTreeId=$(niri msg --json windows | jq ".[] | select(.title == \"idetree:$kak_session\") | .id")
        if [ -z "$FileTreeId" ]; then
        	echo "echo $kak_session"
            echo "connect terminal broot $(dirname $kak_buffile) -g --conf=/home/odmin/.config/broot/ide.hjson"
        else
            niri msg action focus-window --id "$FileTreeId"
        fi
    }
}

# File search command
set-option global grepcmd 'rg --vimgrep'
map -docstring "grep cwd" global user / ":grep-project<ret>"

define-command grep-project %{
    prompt "global search: " %{
        evaluate-commands "grep '%val{text}'"
    }
}

# Extra file picking utilities
map -docstring "pick file" global user f ":pick-file<ret>"
map -docstring "pick file here" global user F ":pick-file-local<ret>"
map -docstring "pick git file" global user g ":pick-git-file<ret>"

define-command pick-file %{
	prompt -menu -shell-script-candidates %{
    	rg --files
	} 'file: ' %{
    	edit -- %val{text}
    }
}
define-command pick-file-local %{
	prompt -menu -shell-script-candidates %{
    	rg --files $(dirname $kak_buffile)
	} 'file: ' %{
    	edit -- %val{text}
    }
}

define-command pick-git-file %{
	prompt -menu -shell-script-candidates %{
    	git diff --relative --diff-filter=MR --name-only
	} 'file: ' %{
    	edit -- %val{text}
	}
}

map global user i ":insert-snippet " -docstring "insert snippet"
declare-option str snippets_dir "~/.config/kak/snippets"
define-command -docstring "poor man's snippets" \
	insert-snippet -params 1 \
	-menu \
	-shell-script-candidates %{
        fd --type file . ~/.config/kak/snippets/ | awk -F '/' '{print $NF}'
    } %{
        reg / "\$[0-9]+"
        execute-keys "|cat %opt{snippets_dir}/%arg{1}<ret>"
    }

map global normal <a-I> '<esc>:format<ret>' -docstring 'format buffer'

# ===========================================================================
# LSP
#

lsp-enable

map global object a '<a-semicolon>lsp-object<ret>' -docstring 'lsp any symbol'
map global object <a-a> '<a-semicolon>lsp-object<ret>' -docstring 'lsp any symbol'
map global object f '<a-semicolon>lsp-object Function Method<ret>' -docstring 'lsp function or method'
map global object t '<a-semicolon>lsp-object Class Interface Module Namespace Struct<ret>' -docstring 'lsp class or module'
map global object d '<a-semicolon>lsp-diagnostic-object --include-warnings<ret>' -docstring 'lsp errors and warnings'
map global object D '<a-semicolon>lsp-diagnostic-object error<ret>' -docstring 'lsp errors'

    # remap s and i
map global goto s i -docstring 'non blank line start'
map global goto S I -docstring 'non blank line start'
map global goto i '<esc>: lsp-implementation<ret>' -docstring 'lsp implementation'

map global goto d '<esc>: lsp-definition<ret>' -docstring 'lsp definition'
map global goto r '<esc>: lsp-references<ret>' -docstring 'lsp references'
map global goto y '<esc>: lsp-type-definition<ret>' -docstring 'lsp type definition'

map global user k '<esc>: lsp-hover<ret>' -docstring 'lsp hover'
map global user K '<esc>: lsp-hover-buffer<ret>' -docstring 'lsp hover buffer'
map global user a '<esc>: lsp-code-actions<ret>' -docstring 'lsp code actions'
map global user l "<esc>: enter-user-mode lsp<ret>" -docstring "enter lsp mode"
map global user r '<esc>: lsp-rename-prompt<ret>'  -docstring 'rename symbol'
map global user s '<esc>: lsp-goto-document-symbol<ret>' -docstring 'jump to document symbol'

map global normal <c-m> ':lsp-selection-range<ret>'  -docstring 'select inner/outer nodes'

#
# LSP
# ===========================================================================

# ===========================================================================
# Plug (plugin manager that just installs things from github)
#
evaluate-commands %sh{
    plugins="$kak_config/plugins"
    mkdir -p "$plugins"
    [ ! -e "$plugins/plug.kak" ] && \
        git clone -q https://github.com/andreyorst/plug.kak.git "$plugins/plug.kak"
    printf "%s\n" "source '$plugins/plug.kak/rc/plug.kak'"
}
plug "andreyorst/plug.kak" noload
#
# Plug
# ===========================================================================

# ===========================================================================
# Surround
#
declare-user-mode surround
map global normal m ":enter-user-mode surround<ret>"  -docstring 'enter surround mode'
map global normal M ''
map global normal <a-m> ''
map global normal <a-M> ''
map global surround a ':surround<ret>' -docstring 'surround'
map global surround d ':delete-surround<ret>' -docstring 'delete'
map global surround t ':select-surrounding-tag<ret>' -docstring 'select tag'
map global surround r ':change-surround<ret>' -docstring 'change'
map global surround i ':lsp-selection-range-select<ret>' -docstring 'change'

#
# Surround
# ===========================================================================

# ===========================================================================
# Other plugins
#
plug "evanrelf/byline.kak" config %{
  require-module "byline"
}

# override termcmd option to launch correct terminal,
# must be in hook to run after autoload
hook global WinCreate .* %{
    set-option global termcmd 'footclient sh -c'
}
evaluate-commands %sh{
  kcr init kakoune
}

#
# Other plugins
# ===========================================================================

# ===========================================================================
# Git integration
#
plug 'chambln/kakoune-kit' config %{
    map global user G ': git status -bs<ret>' -docstring 'git status'
    hook global WinSetOption filetype=git-status %{
        map win normal c ': git commit --verbose '
        map win normal l ': git log --oneline --graph -- <c-x>f'
        map win normal d ': -- %val{selections}<a-!><home> git diff --no-ext-diff'
        map win normal D ': -- %val{selections}<a-!><home> git diff --cached --no-ext-diff'
        map win normal a ': -- %val{selections}<a-!><home> git add '
        map win normal A ': -- %val{selections}<a-!><home> terminal git add -p '
        map win normal r ': -- %val{selections}<a-!><home> git reset '
        map win normal R ': -- %val{selections}<a-!><home> terminal git reset -p '
        map win normal o ': -- %val{selections}<a-!><home> git checkout '
    }
    hook global WinSetOption filetype=git-log %{
        map win normal d     ': %val{selections}<a-!><home> git diff --no-ext-diff'
        map win normal <ret> ': %val{selections}<a-!><home> git show '
        map win normal r     ': %val{selections}<a-!><home> git reset '
        map win normal R     ': %val{selections}<a-!><home> terminal git reset -p '
        map win normal o     ': %val{selections}<a-!><home> git checkout '
    }
}
#
# Git integration
# ===========================================================================

# ===========================================================================
# Buffers
#
plug 'delapouite/kakoune-buffers' %{
  map global normal = q
  map global normal <a-=> Q
  map global normal q b
  map global normal Q B
  map global normal <a-q> <a-b>
  map global normal <a-Q> <a-B>
  map global normal b ': enter-buffers-mode<ret>' -docstring 'buffers'
  map global normal B ': enter-user-mode -lock buffers<ret>' -docstring 'buffers (lock)'
}
# Buffers
# ===========================================================================
#

# ===========================================================================
# JavaScript
#

define-command -hidden extend-javascript-filetype -params 1 %~
    add-highlighter "shared/%arg{1}/code/" regex \b(bigint)\b 0:type
    add-highlighter "shared/%arg{1}/code/module" regex \b([A-Z][a-z]+(?:[A-Z][a-z]+)*)\b 1:type
    add-highlighter "shared/%arg{1}/code/" regex \b(is|keyof)\b 1:keyword
    add-highlighter "shared/%arg{1}/jsx/tag/base/" regex </?([\w-$]+) 1:function
    add-highlighter "shared/%arg{1}/code/" regex \s([!=]==?|[<>]=?|[+*/%-]=?|&&?=?|\|\|?=?|\?\?=?|\*\*=?|\+\+|--|[?:])\s 1:operator

    # add-highlighter "shared/%arg{1}/code/" regex \b(\w+)\b\( 1:function
    # # or
    hook window -group semantic-tokens BufReload .* lsp-semantic-tokens
    hook window -group semantic-tokens NormalIdle .* lsp-semantic-tokens
    hook window -group semantic-tokens InsertIdle .* lsp-semantic-tokens
    hook -once -always window WinSetOption filetype=.* %{ remove-hooks window semantic-tokens }
~

hook global WinSetOption filetype=(javascript|typescript) %{
    extend-javascript-filetype %val{hook_param_capture_1}
}

hook global BufSetOption filetype=(?:javascript|typescript|json|html|css) %{
    set-option buffer formatcmd "prettier --stdin-filepath '%val{buffile}'"
}

#
# JavaScript
# ===========================================================================

hook global EnterDirectory .* %{
    try %{
        echo %arg{1}
        source %sh{ findup '.ide/rc.kak' }
    }
}

# ===========================================================================
# Git Review
#

declare-option str review_rev

define-command review-file %{
    execute-keys 'gh<a-i><a-w>"fyxd'
    edit -scratch "%reg{f}.patch"
    execute-keys '"fP|xargs git diff $kak_opt_review_rev --relative <ret>'
    set-option buffer filetype diff
}

define-command review-diff -params 1 %{
	edit -scratch "review:%arg{1}"
	execute-keys "<esc>! git diff %arg{1} --diff-filter=dr --relative --stat --stat-width=200 <ret>"
    execute-keys %{<esc>| awk -F\| 'NR>1{ print last } { sub(/ [+-]+/, "", $2); sub(/^\s+/, "", $1); last=$1 $2 }' <ret>}
    execute-keys "<esc>| sort -k2n <ret>"
    set-option buffer filetype review
    set-option buffer review_rev %arg{1}
}

hook global BufSetOption filetype=review %{
    map buffer normal <ret> ':review-file <ret>'
}

#
# Git Review
# ===========================================================================
