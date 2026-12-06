#!/usr/bin/env sh
set -e
MIRROR=https://github.com/doitintl/kube-no-trouble/releases/download
APP=kubent

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}
    platform="$os-$arch"
    file="${APP}-${ver}-${platform}.${archive_type}"
    url="$MIRROR/$ver/$file"
    lfile="$DIR/$file"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: invalid sha256 for $url" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dlver () {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" linux arm64
    dl "$ver" linux amd64
    dl "$ver" darwin arm64
    dl "$ver" darwin amd64
    dl "$ver" windows amd64
}

for v in "${@:-0.7.3}"; do
    dlver "$v"
done
