# Issues with this Kakoune configuration

## Lsp:
- undo on lsp action lends me on internal edits of the lsp action instead of on state before action was triggered

## Surround:
- surround with bracket selects between open bracket and inclusive closing bracket, must select inclusively between both brackets
- surround delete doesn't restore my selection after deleting brackets
- surround replace insertes opening bracket where closing must be

## Misc
- block comment doesn't allow cycling - it selects the content of block comment instead of whole comment, while comment must be selected to un-comment a block comment

## Features
- jump to git object (diff)
- spell check
