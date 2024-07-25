#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version="$(<"${release_directory}/../Project/version.txt")"

artifact="dvrescue_CLI_${version}_Mac.dmg"

decklink_sdk="${DECKLINK_SDK:-${HOME}/DeckLinkSDK/Mac}"
sony9pin_sdk="${SONY9PIN_SDK:-${HOME}/Sony9PinRemote}"

#-----------------------------------------------------------------------
# Clean
rm -f "${release_directory}/${artifact}"

#-----------------------------------------------------------------------
# Build
pushd "${release_directory}/../.."
    ./CLI_Compile.sh --enable-arch-x86_64 --enable-arch-arm64 --with-macosx-version-min=10.9 --enable-decklink --with-decklink-sdk="${decklink_sdk}" --enable-sony9pin --with-sony9pin-sdk="${sony9pin_sdk}"
popd

#-----------------------------------------------------------------------
# Package .pkg and .dmg
pushd "${release_directory}/../Project/Mac"
    sh ./mkdmg.sh dvrescue cli "${version}"
popd

#-----------------------------------------------------------------------
# Copy artifact
mv "${release_directory}/../Project/Mac/${artifact}" "${release_directory}/"
