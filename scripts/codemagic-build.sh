#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SDK_VERSION="$(xcrun --sdk iphoneos --show-sdk-version)"
case "$SDK_VERSION" in
	27.*) ;;
	*) echo "Expected an iOS 27 SDK for this workflow, found $SDK_VERSION" >&2; exit 1 ;;
esac

export THEOS="$CM_BUILD_DIR/.theos"
export PATH="$THEOS/bin:$PATH"
export NIGHTLY=0 BUILD_STANDALONE=0

git submodule update --init --recursive
brew install dpkg ldid libarchive openssl@4

if [ ! -d "$THEOS" ]; then
	git clone --recursive https://github.com/theos/theos.git "$THEOS"
fi

TRUSTCACHE_SRC="$CM_BUILD_DIR/.codemagic/trustcache"
mkdir -p "$(dirname "$TRUSTCACHE_SRC")"
git clone --depth 1 https://github.com/CRKatri/trustcache.git "$TRUSTCACHE_SRC"
OPENSSL_PREFIX="$(brew --prefix openssl@4)"
make -C "$TRUSTCACHE_SRC" OPENSSL=1 \
	CFLAGS="-I$OPENSSL_PREFIX/include -DOPENSSL" \
	LDFLAGS="-L$OPENSSL_PREFIX/lib"
export PATH="$TRUSTCACHE_SRC:$PATH"
# CRKatri/trustcache prints its version for -v but currently returns 1 here.
trustcache -v || [ "$?" -eq 1 ]

(cd "$ROOT/Application/Dopamine/Resources" && ./download_bootstraps.sh)
make -j"$(sysctl -n hw.logicalcpu)" all

test -s Application/Dopamine.ipa
test -s Application/Dopamine.tipa
