
define-command \
    -docstring "run command in a fifo buffer with ansi colorization" \
    run-tty -params 1.. %{
        evaluate-commands %sh{
            kill_script=$(mktemp -t kak-ttykill-XXXXXXXX)
            echo "fifo -name '$@' -script 'ttywrap $@ 2>$kill_script"
            echo "ansi-enable"
            echo "hook -always -once buffer BufClose .* %{ nop %sh{ sh $kill_script }"
        }
    }

