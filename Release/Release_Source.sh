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
workspace_directory="$(realpath -- "${release_directory}/../..")"
version="$(<"${release_directory}/../Project/version.txt")"

temp_directory="$(mktemp -d)"
trap 'rm -rf -- "${temp_directory}"' EXIT

#-----------------------------------------------------------------------
# Dependencies
pushd "${temp_directory}"
    mkdir deps_raw

    # MediaInfo, MediaInfoLib and ZenLib
    cp -a "${workspace_directory}/MediaInfo" deps_raw/MediaInfo
    cp -a "${workspace_directory}/MediaInfoLib" deps_raw/MediaInfoLib
    cp -a "${workspace_directory}/ZenLib" deps_raw/ZenLib

    # Qwt
    curl -fLO https://github.com/opencor/qwt/archive/master.zip
    unzip -q master.zip
    mv qwt-master deps_raw/qwt
    rm -f master.zip
    (cd deps_raw/qwt && curl -fL https://github.com/ElderOrb/qwt/commit/3e72164e902cf7a690d19cc0cdf44f9faebbcdc8.patch | patch -p1 > /dev/null)

    # freetype
    curl -fLO https://download.savannah.gnu.org/releases/freetype/freetype-2.13.2.tar.xz
    tar -xf freetype-2.13.2.tar.xz
    mv freetype-2.13.2 deps_raw/freetype
    rm -f freetype-2.13.2.tar.xz

    # harfbuzz
    curl -fLO https://github.com/harfbuzz/harfbuzz/releases/download/8.2.2/harfbuzz-8.2.2.tar.xz
    tar -xf harfbuzz-8.2.2.tar.xz
    mv harfbuzz-8.2.2 deps_raw/harfbuzz
    rm -f harfbuzz-8.2.2.tar.xz

    # ffmpeg (n6.0.1 already contains the DV/AV packet changes the old
    # ffmpeg-av.diff applied)
    git clone --depth 1 https://git.ffmpeg.org/ffmpeg.git deps_raw/ffmpeg --branch n6.0.1

    # yasm
    curl -fLO http://www.tortall.net/projects/yasm/releases/yasm-1.3.0.tar.gz
    tar -zxf yasm-1.3.0.tar.gz
    mv yasm-1.3.0 deps_raw/yasm
    rm -f yasm-1.3.0.tar.gz

    # xmlstarlet
    curl -fLO http://downloads.sourceforge.net/project/xmlstar/xmlstarlet/1.6.1/xmlstarlet-1.6.1.tar.gz
    tar -zxf xmlstarlet-1.6.1.tar.gz
    mv xmlstarlet-1.6.1 deps_raw/xmlstarlet
    rm -f xmlstarlet-1.6.1.tar.gz

    # zlib
    git clone --depth 1 https://github.com/MediaArea/zlib deps_raw/zlib

    # Remove what is not wanted
    for dep in MediaInfo MediaInfoLib ZenLib zlib qwt ffmpeg ; do
        rm -rf "deps_raw/${dep}/.git"*
    done
    rm -rf deps_raw/MediaInfo/.cvsignore
    rm -rf deps_raw/MediaInfo/debian deps_raw/MediaInfo/Project/OBS deps_raw/MediaInfo/Project/Solaris
    rm -rf deps_raw/MediaInfo/Release/source deps_raw/MediaInfo/Release/obs
    rm -rf deps_raw/MediaInfoLib/debian deps_raw/MediaInfoLib/Project/OBS deps_raw/MediaInfoLib/Project/Solaris
    rm -rf deps_raw/ZenLib/debian deps_raw/ZenLib/Project/OBS deps_raw/ZenLib/Project/Solaris
    rm -rf deps_raw/zlib/examples deps_raw/zlib/doc

    # zlib build script and project files
    mkdir -p deps_raw/Shared/Project/zlib
    mv deps_raw/MediaInfoLib/Project/zlib/Compile.sh deps_raw/Shared/Project/zlib
    mv deps_raw/MediaInfoLib/Project/zlib/projects deps_raw/zlib
    rm -rf deps_raw/MediaInfoLib/Project/zlib

    # Autotools
    chmod +x deps_raw/ZenLib/Project/GNU/Library/autogen.sh
    pushd deps_raw/ZenLib/Project/GNU/Library
        ./autogen.sh
    popd
    chmod +x deps_raw/MediaInfoLib/Project/GNU/Library/autogen.sh
    pushd deps_raw/MediaInfoLib/Project/GNU/Library
        ./autogen.sh
    popd
    chmod +x deps_raw/MediaInfo/Project/GNU/CLI/autogen.sh
    pushd deps_raw/MediaInfo/Project/GNU/CLI
        ./autogen.sh
    popd

    # Doxygen
    pushd deps_raw/MediaInfoLib/Source/Doc
        doxygen
    popd
popd

#-----------------------------------------------------------------------
# Source archives
pushd "${temp_directory}"
    cp -a "${release_directory}/.." dvrescue

    # Remove what is not wanted
    rm -rf dvrescue/.git* dvrescue/.cvsignore
    rm -rf dvrescue/Source/GUI/dvrescue/dvrescue-QtAVPlayer/.git*
    rm -rf dvrescue/Release/source dvrescue/Release/obs

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "${temp_directory}/dvrescue_${version}.tar.gz" dvrescue
    BZIP=-9 tar -cj --owner=root --group=root -f "${temp_directory}/dvrescue_${version}.tar.bz2" dvrescue
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "${temp_directory}/dvrescue_${version}.tar.xz" dvrescue
popd

#-----------------------------------------------------------------------
# Unix CLI archives
pushd "${temp_directory}"
    mkdir dvrescue_CLI_GNU_FromSource
    pushd dvrescue_CLI_GNU_FromSource
        cp -a "${release_directory}/.." dvrescue
        cp -a ../deps_raw/ZenLib .
        cp -a ../deps_raw/MediaInfoLib .
        cp -a ../deps_raw/Shared .

        # Script preparation
        mv dvrescue/Project/GNU/CLI/AddThisToRoot_CLI_compile.sh CLI_Compile.sh
        chmod +x CLI_Compile.sh
        chmod +x dvrescue/Project/GNU/CLI/autogen.sh
        chmod +x dvrescue/Project/Mac/BR_extension_CLI.sh
        chmod +x dvrescue/Project/Mac/mkdmg.sh

        # Remove what is not wanted
        rm -rf dvrescue/.git* dvrescue/.cvsignore
        rm -rf dvrescue/Source/GUI/dvrescue/dvrescue-QtAVPlayer/.git*
        rm -rf dvrescue/Release/source dvrescue/Release/obs
        rm -rf dvrescue/debian dvrescue/Project/OBS
        rm -rf dvrescue/Project/GNU/GUI dvrescue/Source/GUI dvrescue/Source/Install
        rm -rf dvrescue/Project/MSVC2017 dvrescue/Project/MSVC2019 dvrescue/Project/MSVC2022
        rm -f dvrescue/Project/Mac/*_GUI.sh
        rm -rf ZenLib/Project/BCB ZenLib/Project/Coverity ZenLib/Project/MSVC2022 ZenLib/Project/MSVC2026
        rm -rf ZenLib/Source/Doc ZenLib/Source/Example
        rm -rf MediaInfoLib/Project/MSCS2008 MediaInfoLib/Project/MSCS2010
        rm -rf MediaInfoLib/Project/MSJS MediaInfoLib/Project/MSVB MediaInfoLib/Project/MSVB2010
        rm -rf MediaInfoLib/Project/MSVC2022 MediaInfoLib/Project/MSVC2026
        rm -rf MediaInfoLib/Project/BCB MediaInfoLib/Project/Coverity MediaInfoLib/Project/Delphi
        rm -rf MediaInfoLib/Project/Java MediaInfoLib/Project/NetBeans MediaInfoLib/Project/PureBasic

        # Autotools
        pushd dvrescue/Project/GNU/CLI
            ./autogen.sh
        popd
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.gz" dvrescue_CLI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.bz2" dvrescue_CLI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.xz" dvrescue_CLI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# Unix GUI archives
pushd "${temp_directory}"
    mkdir dvrescue_GUI_GNU_FromSource
    pushd dvrescue_GUI_GNU_FromSource
        cp -a "${release_directory}/.." dvrescue
        cp -a ../deps_raw/ZenLib .
        cp -a ../deps_raw/MediaInfoLib .
        cp -a ../deps_raw/MediaInfo .
        cp -a ../deps_raw/Shared .
        cp -a ../deps_raw/qwt .
        cp -a ../deps_raw/freetype .
        cp -a ../deps_raw/harfbuzz .
        cp -a ../deps_raw/ffmpeg .
        cp -a ../deps_raw/yasm .
        cp -a ../deps_raw/xmlstarlet .

        # Script preparation
        mv dvrescue/Project/GNU/GUI/AddThisToRoot_GUI_compile.sh GUI_Compile.sh
        chmod +x GUI_Compile.sh
        chmod +x dvrescue/Project/GNU/CLI/autogen.sh
        chmod +x dvrescue/Project/Mac/BR_extension_CLI.sh
        chmod +x dvrescue/Project/Mac/BR_extension_GUI.sh
        chmod +x dvrescue/Project/Mac/mkdmg.sh

        # Remove what is not wanted
        rm -rf dvrescue/.git* dvrescue/.cvsignore
        rm -rf dvrescue/Source/GUI/dvrescue/dvrescue-QtAVPlayer/.git*
        rm -rf dvrescue/Release/source dvrescue/Release/obs
        rm -rf dvrescue/debian dvrescue/Project/OBS
        rm -rf dvrescue/Project/MSVC2017 dvrescue/Project/MSVC2019 dvrescue/Project/MSVC2022
        rm -rf dvrescue/Source/Install
        rm -f dvrescue/Project/Mac/*_CLI.sh
        rm -rf ZenLib/Project/BCB ZenLib/Project/Coverity ZenLib/Project/MSVC2022 ZenLib/Project/MSVC2026
        rm -rf ZenLib/Source/Doc ZenLib/Source/Example
        rm -rf MediaInfoLib/Project/MSCS2008 MediaInfoLib/Project/MSCS2010
        rm -rf MediaInfoLib/Project/MSJS MediaInfoLib/Project/MSVB MediaInfoLib/Project/MSVB2010
        rm -rf MediaInfoLib/Project/MSVC2022 MediaInfoLib/Project/MSVC2026
        rm -rf MediaInfoLib/Project/BCB MediaInfoLib/Project/Coverity MediaInfoLib/Project/Delphi
        rm -rf MediaInfoLib/Project/Java MediaInfoLib/Project/NetBeans MediaInfoLib/Project/PureBasic
        rm -rf MediaInfo/Project/MSVC2022 MediaInfo/Project/MSVC2026 MediaInfo/Project/BCB
        rm -rf MediaInfo/Project/GNU/GUI MediaInfo/Project/Mac MediaInfo/Source/GUI
        rm -f MediaInfo/History_GUI.txt

        # Autotools
        pushd dvrescue/Project/GNU/CLI
            ./autogen.sh
        popd
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.gz" dvrescue_GUI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.bz2" dvrescue_GUI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.xz" dvrescue_GUI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# All inclusive archive (Windows)
pushd "${temp_directory}"
    mkdir dvrescue_AllInclusive
    pushd dvrescue_AllInclusive
        cp -a "${release_directory}/.." dvrescue
        cp -a ../deps_raw/zlib .
        cp -a ../deps_raw/ZenLib .
        cp -a ../deps_raw/MediaInfoLib .
        cp -a ../deps_raw/MediaInfo .
        cp -a ../deps_raw/freetype .
        cp -a ../deps_raw/harfbuzz .
        cp -a ../deps_raw/ffmpeg .
        cp -a ../deps_raw/yasm .
        cp -a ../deps_raw/qwt .

        # Remove what is not wanted
        rm -rf dvrescue/.git* dvrescue/.cvsignore
        rm -rf dvrescue/Source/GUI/dvrescue/dvrescue-QtAVPlayer/.git*
        rm -rf dvrescue/Release/source dvrescue/Release/obs
        rm -rf dvrescue/debian dvrescue/Project/OBS
        rm -rf dvrescue/Project/Mac
        rm -rf dvrescue/Project/MSVC2017 dvrescue/Project/MSVC2019
    popd

    7za a -t7z -mx=9 -bd "${temp_directory}/dvrescue_${version}_AllInclusive.7z" dvrescue_AllInclusive > /dev/null
popd

#-----------------------------------------------------------------------
# OBS source archive
pushd "${temp_directory}"
    mkdir -p obs/dvrescue
    cp -a "${release_directory}/.." obs/dvrescue/dvrescue
    cp -a deps_raw/ffmpeg deps_raw/freetype deps_raw/harfbuzz deps_raw/xmlstarlet obs/dvrescue/
    cp -a deps_raw/ZenLib deps_raw/MediaInfoLib deps_raw/MediaInfo obs/dvrescue/

    pushd obs/dvrescue/dvrescue
        rm -rf .git* .cvsignore
        rm -rf Source/GUI/dvrescue/dvrescue-QtAVPlayer/.git*
        rm -rf Release/source Release/obs
        rm -rf debian Project/OBS
    popd

    pushd obs
        XZ_OPT=-9e tar -cJ --owner=root --group=root -f "${temp_directory}/dvrescue_${version}.orig.tar.xz" dvrescue
    popd
popd

#-----------------------------------------------------------------------
# Copy the source packages to the source directory
mkdir -p "${release_directory}/source"
cp "${temp_directory}/dvrescue_${version}.tar.gz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_${version}.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/dvrescue_${version}.tar.xz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_${version}_AllInclusive.7z" "${release_directory}/source"
cp "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/dvrescue_CLI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/dvrescue_GUI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
cp "${temp_directory}/dvrescue_${version}.orig.tar.xz" "${release_directory}/source"
