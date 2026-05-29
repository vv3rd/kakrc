
try %{
    rename-session %sh{
        dir="$(git rev-parse --show-toplevel || pwd)"
        echo $(basename $dir)
    }
} catch %{}

hook global FocusIn .* %{ write-all }

enable-auto-pairs

# Set the colour scheme
# colorscheme palenight
source '~/.config/kak/theme.kak'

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
add-highlighter global/ wrap -word -indent -marker "↳"

# Clipboard management mappings
define-command copy-to-system %{
    nop %sh{
        printf %s "$kak_selections" | setsid -f wl-copy >/dev/null 2>&1
    }
}
map -docstring "yank into system clipboard" global user y ":copy-to-system<ret>"
map -docstring "paste the clipboard"        global user p "<a-!> wl-paste<ret>"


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
            echo "connect terminal broot -g --conf=/home/odmin/.config/broot/ide.hjson"
        else
            niri msg action focus-window --id "$FileTreeId"
        fi
    }
}

# File search command
set-option global grepcmd 'rg --vimgrep'
map -docstring "grep cwd" global user / ":grep "

# Extra file picking utilities
map -docstring "pick file" global user f ":pick-file<ret>"
map -docstring "pick file" global user F ":pick-file-local<ret>"
map -docstring "pick git file" global user g ":pick-git-file<ret>"

define-command pick-file %{
	prompt -menu -shell-script-candidates %{
    	rg --files
	} 'File: ' %{
    	edit -- %val{text}
    }
}
define-command pick-file-local %{
	prompt -menu -shell-script-candidates %{
    	rg --files $(dirname $kak_buffile)
	} 'File: ' %{
    	edit -- %val{text}
    }
}

define-command pick-git-file %{
	prompt -menu -shell-script-candidates %{
    	git diff HEAD --relative --diff-filter=MR --name-only
	} 'File: ' %{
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
# Formatting
#

hook -group lsp-language-id global BufSetOption filetype=(?:javascript|typescript|json|html|css) %{
    set-option global formatcmd "prettier --stdin-filepath %val{buffile}"
}

#
# Formatting
# ===========================================================================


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
map global goto i <esc>:lsp-implementation<ret> -docstring 'lsp implementation'

map global goto d <esc>:lsp-definition<ret> -docstring 'lsp definition'
map global goto r <esc>:lsp-references<ret> -docstring 'lsp references'
map global goto y <esc>:lsp-type-definition<ret> -docstring 'lsp type definition'

map global user k '<esc>:lsp-hover<ret>' -docstring 'lsp hover'
map global user K '<esc>:lsp-hover-buffer<ret>' -docstring 'lsp hover buffer'
map global user a '<esc>:lsp-code-actions<ret>' -docstring 'lsp code actions'
map global user l "<esc>:enter-user-mode lsp<ret>" -docstring "enter lsp mode"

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
map global surround a ':surround<ret>' -docstring 'surround'
map global surround d ':delete-surround<ret>' -docstring 'delete'
map global surround t ':select-surrounding-tag<ret>' -docstring 'select tag'
map global surround r ':change-surround<ret>' -docstring 'change'
map global user s ":enter-user-mode surround<ret>"  -docstring 'enter surround mode'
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
        map window normal c ': git commit --verbose '
        map window normal l ': git log --oneline --graph -- <c-x>f'
        map window normal d ': -- %val{selections}<a-!><home> git diff --no-ext-diff'
        map window normal D ': -- %val{selections}<a-!><home> git diff --cached --no-ext-diff'
        map window normal a ': -- %val{selections}<a-!><home> git add '
        map window normal A ': -- %val{selections}<a-!><home> terminal git add -p '
        map window normal r ': -- %val{selections}<a-!><home> git reset '
        map window normal R ': -- %val{selections}<a-!><home> terminal git reset -p '
        map window normal o ': -- %val{selections}<a-!><home> git checkout '
    }
    hook global WinSetOption filetype=git-log %{
        map window normal d     ': %val{selections}<a-!><home> git diff --no-ext-diff'
        map window normal <ret> ': %val{selections}<a-!><home> git show '
        map window normal r     ': %val{selections}<a-!><home> git reset '
        map window normal R     ': %val{selections}<a-!><home> terminal git reset -p '
        map window normal o     ': %val{selections}<a-!><home> git checkout '
    }
}
#
# Git integration
# ===========================================================================

# ===========================================================================
# Buffers
#
plug 'delapouite/kakoune-buffers' %{
  map global normal ^ q
  map global normal <a-^> Q
  map global normal q b
  map global normal Q B
  map global normal <a-q> <a-b>
  map global normal <a-Q> <a-B>
  map global normal b ': enter-buffers-mode<ret>' -docstring 'buffers'
  map global normal B ': enter-user-mode -lock buffers<ret>' -docstring 'buffers (lock)'
}
# Buffers
# ===========================================================================
