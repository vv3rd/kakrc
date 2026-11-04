# Issues with this Kakoune configuration

## Lsp:
- undo on lsp action lends me on internal edits of the lsp action instead of on state before action was triggered
- object selection works strange, selecting function selects the outmost function

## Surround:
- surround with bracket selects between open bracket and inclusive closing bracket, must select inclusively between both brackets
- surround delete doesn't restore my selection after deleting brackets
- surround replace insertes opening bracket where closing must be

## Features
- jump to git object (diff)
- spell check
- hex colors highlighting, css colors highlighting in css files
- Global search should use search register
- full config reload
- visual feedback for yank
- indication of number of cursors above and below view

## Non-Pluggable, should be built in

- Vertical movement on softwrapped lines
- Self-documentation or self-explanation of commands/aliases/keys
- Register history, ability to open register history as buffer
- Under-line buffers, a type of UI element that creates an editable space of fixed height under a line of another buffer. Usefull for multi-file editing, diagnostic copying, virtual text and many many more.

## Might be non-pluggable
- block comment doesn't allow cycling - it selects the content of block comment instead of whole comment, while comment must be selected to un-comment a block comment
- Go to file doen't work with http protocol (and other protocols) and doesn't support line:column syntax
- colorized lsp hover popups
- Problem with some stdins, kakoune becomes unresponsive and treats keyboard as stdin
- might be wl-clip issues, might be fixable in kakoune - broken encoding cannot be copied
