{ lib, stdenv, fetchurl, dpkg, autoPatchelfHook, makeWrapper
, alsa-lib, freetype, fontconfig, lcms2, libjpeg_turbo, libbsd, libxml2, zlib
, libGL, vulkan-loader, util-linux
, libx11, libxext, libxi, libxrender, libxtst
, gtk3, glib, gdk-pixbuf, cairo, pango, atk
, ffmpeg-full, yt-dlp, mediainfo, dvdauthor, exiftool, mkvtoolnix-cli, _7zz, xdg-utils
}:

stdenv.mkDerivation rec {
  pname = "shutter-encoder";
  version = "20.5";

  src = fetchurl {
    name = "shutter-encoder-${version}.deb";
    url = "https://www.shutterencoder.com/old%20versions/Shutter%20Encoder%20${version}%20Linux%2064bits.deb";
    hash = "sha256-iCoEEV/7FDyIeg89J44weaeRlNwzrsw5fse0cgD9VVM=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper ];

  buildInputs = [
    alsa-lib freetype fontconfig lcms2 libjpeg_turbo libbsd libxml2 zlib
    libGL vulkan-loader util-linux stdenv.cc.cc.lib
    libx11 libxext libxi libxrender libxtst
  ];

  autoPatchelfIgnoreMissingDeps = true;

  sourceRoot = "root";
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/applications $out/share/icons/hicolor/256x256/apps
    cp -r opt $out/

    app="$out/opt/shutter-encoder"

    makeWrapper "$app/bin/Shutter Encoder" $out/bin/shutter-encoder \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
        libx11 libxext libxi libxrender libxtst libGL vulkan-loader
        alsa-lib fontconfig freetype
        gtk3 glib gdk-pixbuf cairo pango atk
      ]} \
      --prefix PATH : ${lib.makeBinPath [
        ffmpeg-full yt-dlp mediainfo dvdauthor exiftool mkvtoolnix-cli _7zz xdg-utils
      ]}

    cp "$app/lib/Shutter_Encoder.png" \
      $out/share/icons/hicolor/256x256/apps/shutter-encoder.png

    cat > $out/share/applications/shutter-encoder.desktop <<EOF
    [Desktop Entry]
    Name=Shutter Encoder
    Comment=Video, audio and image converter
    Exec=$out/bin/shutter-encoder %F
    Icon=shutter-encoder
    Terminal=false
    Type=Application
    Categories=AudioVideo;Video;
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Video, audio and image converter built on FFmpeg";
    homepage = "https://www.shutterencoder.com";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "shutter-encoder";
  };
}
