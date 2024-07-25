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

#-----------------------------------------------------------------------
# Create obs repository
mkdir "${release_directory}/obs"

cp "${release_directory}/../Project/OBS/dvrescue.spec" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/dvrescue.changes" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/dvrescue.dsc" "${release_directory}/obs/"
cp "${release_directory}/../Project/OBS/PKGBUILD" "${release_directory}/obs/"

cp "${release_directory}/../debian/changelog" "${release_directory}/obs/debian.changelog"
cp "${release_directory}/../debian/compat" "${release_directory}/obs/debian.compat"
cp "${release_directory}/../debian/control" "${release_directory}/obs/debian.control"
cp "${release_directory}/../debian/copyright" "${release_directory}/obs/debian.copyright"
cp "${release_directory}/../debian/dvrescue.dirs" "${release_directory}/obs/debian.dvrescue.dirs"
cp "${release_directory}/../debian/dvrescue.install" "${release_directory}/obs/debian.dvrescue.install"
cp "${release_directory}/../debian/dvrescue-gui.dirs" "${release_directory}/obs/debian.dvrescue-gui.dirs"
cp "${release_directory}/../debian/dvrescue-gui.install" "${release_directory}/obs/debian.dvrescue-gui.install"
cp "${release_directory}/../debian/rules" "${release_directory}/obs/debian.rules"

# The OBS source archive includes the bundled dependencies (ffmpeg, freetype,
# harfbuzz, xmlstarlet, ZenLib, MediaInfoLib, MediaInfo), named as expected
# by DEBTRANSFORM-TAR
cp "${release_directory}/source/dvrescue_${version}.orig.tar.xz" "${release_directory}/obs/dvrescue_${version}.tar.xz"
