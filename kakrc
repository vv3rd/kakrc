set-option global startup_info_version 999999
# Set the colour scheme
colorscheme gruvbox-dark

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
map -docstring "yank the selection into the clipboard" global user y "<a-|> wl-copy<ret>"
map -docstring "paste the clipboard" global user p "<a-!> wl-paste<ret>"
map -docstring "close" global user x ":write-all-quit<ret>"
map -docstring "open file explorer" global user f ":file-tree<ret>"

define-command -docstring "launch file explorer" file-tree %{
    set-option local termcmd "footclient --title='KakFileTree-%val{session}' sh -c"
    evaluate-commands %sh{
        FileTreeId=$(niri msg --json windows | jq ".[] | select(.title == \"KakFileTree-$kak_session\") | .id")
        if [ -z "$FileTreeId" ]; then
        	echo "echo $kak_session"
            echo "connect terminal broot -g --conf=/home/odmin/.config/broot/ide.hjson"
        else
            niri msg action focus-window --id "$FileTreeId"
        fi
    }
}

# ===========================================================================
# <LSP
#
eval %sh{kak-lsp}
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
#
# LSP>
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
map global surround s ':surround<ret>' -docstring 'surround'
map global surround d ':delete-surround<ret>' -docstring 'delete'
map global surround t ':select-surrounding-tag<ret>' -docstring 'select tag'
map global user s ':enter-user-mode surround<ret>'  -docstring 'Enter surround mode'
map global user S ':change-surround<ret>' -docstring 'replace surround'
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
    map global user g ': git status -bs<ret>' -docstring 'git status'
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
