

# Linux / macOS compatibility.
switch (uname)
    case "Linux"
        alias copy        'wl-copy'
        alias copy-secret 'wl-copy --sensitive'
        alias open        'xdg-open'
    case "Darwin"
        alias copy 'pbcopy'
        alias uuidgen "uuidgen | tr [:upper:] [:lower:]"
        # Use GNU coreutils instead of BSD ones.
        alias ls       'gls --color=auto'
        alias readlink 'greadlink'
        alias head     'ghead'
end


# Common shortenings

alias ll  'ls -oh --time-style=+%Y-%m-%d'
alias llh 'ls -alh'
alias sl  'ls'
alias l   'ls -CF'
function c -d "cd && l";
  cd $argv; and l
end


alias py  'python3'
alias ipy 'ipython3'
alias les 'less -R'
alias del 'trash'
alias vi  'nvim'
alias hd  'hexdump -C'
alias rf  'readlink -f'
function wh -d "Like `which`, but dereference links";
    if which $argv >/dev/null;
        readlink -f (which $argv);
    end;
end
alias wdiff 'git diff --no-index --word-diff=color'

# Git-related

alias gs 'git status'
alias ga 'git add'
alias co 'git checkout'
abbr rename-branch 'git branch --move (git branch --show-current)'
abbr gl 'git log'
abbr gll 'git log -n1'

# Similar to `git log --graph --oneline`, but with time added
# You can use it:
#   - with `branchA..branchB` to see the difference between the two, in commits
#   - with `--all` to show you the *whole* graph, with all branches/tags/commits
alias gitgraph "git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr)%Creset'"


# Commonly-used helper functions

alias lowercase 'tr [:upper:] [:lower:]'
alias uppercase 'tr [:lower:] [:upper:]'

function d -d "Run stdout of command to /dev/null"; eval "$argv > /dev/null"; end
function e -d "Run stderr of command to /dev/null"; eval "$argv 2>/dev/null"; end
function de -d "Run both stdout and stderr of command to /dev/null"; eval "$argv 2>&1 > /dev/null"; end

function bell -d "Ring the terminal bell for 5 seconds"
    for i in (seq 5);
        printf "\x07"
        sleep 1
    end
end

function field --description "Print n-th field of stdin to stdout"
    set n $argv[1]
    if [ -z (string match --regex '^\d+$' $n) ];
        echo "usage: field <N>" >&2
        echo "    (prints n-th field of stdin to stdout, where n is a natural number)" >&2
        return -1
    end
    awk '{print $'$n'}'
end

function reverse -d "Print lines from standard input, in reverse order"
    python3 -c 'import sys; print("".join(reversed(sys.stdin.readlines())), end="")'
end

function range -d "Like head and tail, but with a range."

    function print_usage
        echo "Usage:"
        echo "  cat ./file.txt | range [MIN] MAX"
        echo ""
        echo " or"
        echo ""
        echo "  range MIN MAX ./file.txt"
    end

    if [ (count $argv) -eq 1 ]
        if [ $argv[1] = "-h" ] || [ $argv[1] = "--help" ];
            print_usage
            return 0
        else
            # Pipe mode, behave like `head`
            set first_line 1
            set last_line $argv[1]
        end
    else if [ (count $argv) -eq 2 ]
        # Pipe mode, range
        set first_line $argv[1]
        set last_line $argv[2]
    else if [ (count $argv) -eq 3 ]
        # Read file, range
        set first_line $argv[1]
        set last_line $argv[2]
        set filename $argv[3]
    else
        print_usage
        return 1
    end

    if ! test -f $filename;
        echo "No such filename: $filename"
        return 1
    end

    if [ $first_line -lt 1 ]
        set first_line 1
    end

    if [ $last_line -lt $first_line ]
        set last_line $first_line
    end

    set num_lines (math $last_line - $first_line + 1)

    if set -q filename;
        cat $filename | head -n $last_line | tail -n $num_lines
    else
        head -n $last_line | tail -n $num_lines
    end
end

function random_token --description 'Generate a random hex token with N (default 8) bytes of entropy'
    set n 8
    if [ (count $argv) -eq 1 ];
        set n $argv[1]
    end
    python3 -c "import secrets; print(secrets.token_hex($n), end='')"
end


# PKIX- & programming-related functions

function pemless -d "Like `less`, but for a list of PEM-formatted certificates."
    openssl crl2pkcs7 -nocrl -certfile $argv[1] | openssl pkcs7 -print_certs -text -noout | less
end

function subject -d "Print subject of X.509 CRT or CSR"
    set filename $argv[1]
    if echo $filename | grep -qE '[\._](pem|crt)$'
        openssl x509 -noout -subject -in $filename | cut -d/ -f2- | tr / ,
    else if echo $filename | grep -qE '[\._]csr$'
        openssl req -noout -subject -in $filename | cut -d/ -f2- | tr / ,
    else
        echo "Unknown file extension"
    end
end

function parse_unix_timestamp
    set -l SCRIPT 'import datetime, sys; ts = int(sys.stdin.read().strip()); print(datetime.datetime.fromtimestamp(ts).astimezone(datetime.timezone.utc).isoformat())'
    if [ (count $argv) -lt 1 ]
        py -c $SCRIPT
    else
        echo $argv | py -c $SCRIPT
    end
end

function jws_pprint -d "Pretty print a JSON web signature"
    if [ (count $argv) -eq 0 ] # stdin
        read -l JWT
        set JOSE_HEADER (echo $JWT | cut -d. -f1 | base64url_decode)
        set CLAIMS_SET (echo $JWT| cut -d. -f2 | base64url_decode)
    else if [ -e $argv[1] -a -f $argv[1] ]  # filename
        set JOSE_HEADER (cat $argv[1] | cut -d. -f1 | base64url_decode)
        set CLAIMS_SET (cat $argv[1] | cut -d. -f2 | base64url_decode)
    else  # literal
        set JOSE_HEADER (echo $argv[1] | cut -d. -f1 | base64url_decode)
        set CLAIMS_SET (echo $argv[1] | cut -d. -f2 | base64url_decode)
    end

    echo "JOSE header:"
    echo $JOSE_HEADER | jq .
    echo "Claims Set (payload):"
    echo $CLAIMS_SET | jq .
end

function copy_ghci -d "Like \"copy\", but suitably escaped for ghci"
    py -c 'import sys; print("".join([":{\n", *sys.stdin.readlines(), ":}"]))' | copy
end

function rawgh -d "Convert URL of Github file to its *raw* version"
    if [ (count $argv) -gt 1 ]
        echo "rawgh: Expecting a single argument!" 1>&2
        return 1
    end
    # Change domain name, remove `blob/` from path.
    echo $argv[1] | sed -e 's/github.com/raw.githubusercontent.com/' -e 's_blob/__'
end

function get_source_pypi_package -d "Interactively fetch a source Python package from PyPI"
    set --local URL https://pypi.org/pypi/$argv[1]/json
    echo "Fetching versions for package $argv[1]"
    set --local VERSIONS (curl -s $URL | jq -r '.releases | keys[]' | string collect -N)
    printf "Versions:\n$VERSIONS"
    echo ""
    printf "Choose version: "
    read --local VERSION
    echo "Fetching source package for $argv[1], version $VERSION"

    set --local PKG (curl -s $URL | jq -r ".releases[\"$VERSION\"][] | select(.python_version == \"source\") | .url")
    wget $PKG
end


# Encoding & decoding functions

function yaml2json
    py -c 'import json, sys, yaml; json.dump(yaml.safe_load(sys.stdin), sys.stdout)'
end

function json2yaml
    py -c 'import json, sys, yaml; yaml.safe_dump(json.load(sys.stdin), sys.stdout)'
end

function urlencode -d "URL-encode data (`application/x-www-form-urlencoded`)"
    set CMD "import sys, urllib.parse as p; print(p.quote(sys.stdin.buffer.read()), end=\"\")"
    if [ (count $argv) = 0 ];
        py -c $CMD
    else
        echo -n $argv | py -c $CMD
    end
end

function urldecode -d "Decode URL-encoded (`application/x-www-form-urlencoded`) data"
    set CMD "import sys, urllib.parse as p; print(p.unquote(sys.stdin.read()), end=\"\")"
    if [ (count $argv) = 0 ];
        py -c $CMD
    else
        echo $argv | py -c $CMD
    end
end

function base64url_decode -d "Decode the `base64url` encoding; see RFC 7515, §2"
    set PYCMD 'import sys, base64; print(base64.urlsafe_b64decode(sys.stdin.read() + "===").decode("utf8"), end="")'
    if [ -n $argv ]
        cat $argv[1] | python3 -c $PYCMD
    else
        python3 -c $PYCMD
    end
end

function quoted_printable_decode -d "Decode quoted-printable encoding"
    set PYCMD 'import sys, quopri; print(quopri.decodestring(sys.stdin.read()).decode())'
    if [ -n $argv ]
        cat $argv[1] | python3 -c $PYCMD
    else
        python3 -c $PYCMD
    end
end


# OS-specific functions

if [ (uname) = "Linux" ];
    function flush_kernel_buffers -d "Flush Linux kernel's data cache to disk and drop them"
        free -h
        echo "Flushing kernel buffers to disk... "
        if [ (id --user) -ne 0 ]
            sync; and sudo sh -c "echo 3 > /proc/sys/vm/drop_caches"
        else
            sync; and echo 3 > /proc/sys/vm/drop_caches
        end
        if [ $status -eq 0 ];
            echo "Buffers flushed!"
            free -h
        end
    end

    function unpack_rpm --description "Unpack RPM to directory"
        function print_usage
            echo "Usage: unpack_rpm some_package.rpm"
            echo "  (unpacks some_package.rpm to a directory named `some_package`)"
        end
        if [ (count $argv) -ne 1 ]
            print_usage
            return 0
        end
        if [ $argv[1] = "-h" ] || [ $argv[1] = "--help" ];
            print_usage
            return 0
        end

        set rpm (readlink -f $argv[1])
        set dir (basename $rpm .rpm)
        mkdir -p $dir
        pushd $dir
        rpm2cpio $rpm | cpio -imdv
        popd
    end
end

if [ (uname) = "Darwin" ]
    function read_plist -d "Pretty-print .plist (property list) files"
        # Not everything can be transformed into JSON, but can be pretty-printed.
        plutil -p $argv[1]
    end
end
