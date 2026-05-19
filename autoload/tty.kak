define-command emulate -params 1.. -docstring "run command in a fifo buffer with ansi colorization" %{
    evaluate-commands %sh{
        kill_script=$(mktemp -t kak-ttykill-XXXXXXXX)
        echo "fifo -name '$1 $2' -script 'ttywrap $@ 2>$kill_script'"
        echo "ansi-enable"
        echo "hook -always -once buffer BufClose .* %{ nop %sh{ sh $kill_script } }"
    }
}

alias global em emulate
