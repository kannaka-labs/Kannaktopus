#!/usr/bin/env bash
# curl with a bearer token that is on no command line: other programs on the machine can read those.

# curl_with_key <token> <curl arguments...>
# Standard input stays free for the request body. curl reads the header from a pipe. On Windows, where a native curl
# cannot open the shell's pipes, it reads a private temporary file that is deleted when curl ends.
curl_with_key() {
    local key="$1"; shift
    case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*)
            (
                file=$(mktemp) || exit 1
                trap 'rm -f "$file"' EXIT
                printf 'Authorization: Bearer %s\n' "$key" > "$file" || exit 1
                curl -H "@$(cygpath -m "$file")" "$@"
            ) ;;
        *)  curl -H @<(printf 'Authorization: Bearer %s\n' "$key") "$@" ;;
    esac
}
