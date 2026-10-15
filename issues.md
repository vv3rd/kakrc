# Issues with this Kakoune configuration

## Lsp:
- undo on lsp action lends me on internal edits of the lsp action instead of on state before action was triggered

## Surround:
- surround with bracket selects between open bracket and inclusive closing bracket, must select inclusively between both brackets
- surround delete doesn't restore my selection after deleting brackets
- surround replace insertes opening bracket where closing must be

## Features
- jump to git object (diff)
- spell check

## Non-Pluggable, should be built in

- Vertical movement on softwrapped lines
- Self-documentation or self-explanation of commands/aliases/keys
- Register history, ability to open register history as buffer
- Under-line buffers, a type of UI element that creates an editable space of fixed height under a line of another buffer. Usefull for multi-file editing, diagnostic copying, virtual text and many many more.

## Might be non-pluggable
- block comment doesn't allow cycling - it selects the content of block comment instead of whole comment, while comment must be selected to un-comment a block comment
- Go to file doen't work with http protocol (and other protocols) and doesn't support line:column syntax
