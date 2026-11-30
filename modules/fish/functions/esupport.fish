function esupport
    set -l ESUPPORT (sudo dmidecode -t system | string match '*Serial*' | string replace -r '.*:\s*' '')
    echo $ESUPPORT | wl-copy
    echo "Copied to clipboard: $ESUPPORT"
end
