#!/usr/bin/env bash

# Enable errexit: Exit if any "simple command" fails
set -e

BINARY_DIR=/usr/local/bin/
TEMPLATES_DIR=~/.appledoc

usage() {
cat <<EOF
Usage: $0 [-b binary_path] [-t templates_path]

Builds and installs appledoc

OPTIONS:
    -b  Path where binary will be installed. Default is $BINARY_DIR
    -t  Path where templates will be installed. Default is $TEMPLATES_DIR
    
EOF
}

while getopts "hb:t:" OPTION
do
    case $OPTION in
        h) usage
           exit 0;;
        b)
           BINARY_DIR=$OPTARG;;
        t)
           INSTALL_TEMPLATES="YES"
           echo "arg is = $OPTARG"
           if [ "$OPTARG" != "default" ]; then
              TEMPLATES_DIR=$OPTARG
           fi
           ;;
        [?])
            usage
            exit 1;;
    esac
done

BUILD_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/appledoc-build.XXXXXX")"
trap 'rm -rf "$BUILD_ROOT"' EXIT
DERIVED_DATA="$BUILD_ROOT/DerivedData"
DSTROOT="$BUILD_ROOT/DSTROOT"
BUILT_BINARY="$DSTROOT/usr/local/bin/appledoc"

echo "Building..."
xcodebuild -workspace appledoc.xcworkspace \
    -scheme appledoc \
    -derivedDataPath "$DERIVED_DATA" \
    -configuration Release \
    DSTROOT="$DSTROOT" \
    install

if [ ! -x "$BUILT_BINARY" ]; then
    echo "error: Expected installed binary was not created at '$BUILT_BINARY'." >&2
    exit 1
fi

echo "Installing binary to $BINARY_DIR"
install -v "$BUILT_BINARY" "$BINARY_DIR"

if [ "$INSTALL_TEMPLATES" == "YES" ]; then
    echo "Copying templates to $TEMPLATES_DIR"
    cp -R Templates/ "$TEMPLATES_DIR"
fi
