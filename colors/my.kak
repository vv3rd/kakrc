evaluate-commands %sh{
    base00=2d353b # default darker bg, bg0
    base01=343f44 # dark bg, bg1
    base02=475258 # least dark bg, bg2
    base03=859289 # bright bg, bg3
    base04=9da9a0 # dark fg, gray0
    base05=d3c6aa # default fg, gray1
    base06=e6e2cc # light fg, gray2
    base07=fdf6e3 # lightest fg, fg
    base08=e67e80 # red
    base09=e69875 # orange
    base0A=dbbc7f # yellow
    base0B=a7c080 # green
    base0C=83c092 # cyan, aqua
    base0D=7fbbb3 # blue
    base0E=d699b6 # purple
    base0F=9da9a0 # dark red or brown, bg_visual

    gray="rgb:$base0F"
    red="rgb:$base08"
    green="rgb:$base0B"
    yellow="rgb:$base0A"
    blue="rgb:$base0D"
    purple="rgb:$base0E"
    aqua="rgb:$base0C"
    orange="rgb:$base09"

    bg="rgb:$base00"
    bg_alpha="rgba:${base00}a0"
    bg1="rgb:$base01"
    bg2="rgb:$base02"
    bg3="rgb:$base03"

    fg="rgb:$base05"
    fg_alpha="rgba:${base06}a0"
    fg0="rgb:$base07"
    fg2="rgb:$base06"
    fg3="rgb:$base04"

    echo "
        # Code highlighting
        face global value         ${yellow}
        face global type          ${aqua}
        face global variable      ${fg}
        face global module        ${green}
        face global function      ${blue}
        face global string        ${green}
        face global keyword       ${purple}
        face global operator      ${fg0}
        face global attribute     ${orange}
        face global comment       ${bg3}+i
        face global documentation comment
        face global meta          ${aqua}
        face global builtin       ${fg}+b

        # Markdown highlighting
        face global title     ${green}+b
        face global header    ${orange}
        face global mono      ${fg2}
        face global block     ${aqua}
        face global link      ${blue}+u
        face global bullet    ${yellow}
        face global list      ${fg}

        face global PrimaryCursor      ${bg},${fg}+fg
        face global SecondaryCursor    ${bg},${fg3}+fg
        face global PrimaryCursorEol   ${bg},${fg}+fg
        face global SecondaryCursorEol ${bg},${fg3}+fg

        face global Default            ${fg},${bg}
        face global PrimarySelection   ,${bg2}+g
        face global SecondarySelection ,${bg2}+g
        face global PhantomSelection   rgb:000000,${green}+F
        face global LineNumbers        ${bg2}
        face global LineNumberCursor   ${yellow},${bg1}
        face global LineNumbersWrapped ${bg1}
        face global MenuForeground     ${bg2},${blue}
        face global MenuBackground     ${fg},${bg2}
        face global MenuInfo           ${bg}
        face global Information        ${fg},${bg1}
        face global Error              ${bg},${red}
        face global DiagnosticError    ,,${red}+c
        # face global DiagnosticHint dunno
        # face global DiagnosticInfo dunno
        face global DiagnosticWarning  ,,${yellow}+c
        face global StatusLine         ${fg},${bg1}
        face global StatusLineMode     ${yellow}+b
        face global StatusLineInfo     ${purple}
        face global StatusLineValue    ${red}
        face global StatusCursor       ${bg},${fg}
        face global Prompt             ${yellow}
        face global MatchingChar       ${fg},${bg3}+b
        face global BufferPadding      ${bg2},${bg}
        face global Whitespace         ${bg2}+f
    "
}

