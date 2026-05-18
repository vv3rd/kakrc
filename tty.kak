
define-command \
    -docstring "run command in a fifo buffer with ansi colorization" \
    ttyrun -params 1.. %{
        execute-keys %sh{
            kill_command=$(mktemp -t kak-ttykill-XXXXXXXX)
            echo ":fifo -name '$1 $2' -script '$@'<ret>"
            echo ":ansi-enable<ret>"
            echo ":hook -always -once buffer BufClose .* %{ nop %sh{ eval $(cat $kill_command) } }<ret>"
        }
    }

