set -l effort high

while test (count $argv) -gt 0
    switch $argv[1]
        case -l
            set effort low
            set -e argv[1]
        case -m
            set effort medium
            set -e argv[1]
        case -h
            set effort high
            set -e argv[1]
        case --
            set -e argv[1]
            break
        case '*'
            break
    end
end

set -l query "$argv"
if test -z "$query"
    return 1
end

set -l cmd (agy-how "$effort" "$query" | string collect | string trim)
set -l rc $pipestatus[1]

if test $rc -eq 0 -a -n "$cmd"
    commandline -r -- "$cmd"
    commandline -f repaint
end
