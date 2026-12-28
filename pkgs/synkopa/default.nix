{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, wrapGAppsHook3
, webkitgtk_4_1
, gtk3
, glib-networking
, alsa-lib
, dbus
, libjack2
, lilv
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "synkopa";
  version = "0.9.69";

  src = fetchurl {
    url = "https://github.com/miskibin/synkopa/releases/download/v${finalAttrs.version}/Synkopa_${finalAttrs.version}_amd64.deb";
    hash = lib.fakeHash; # replace with the hash Nix reports
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook wrapGAppsHook3 ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    glib-networking
    alsa-lib
    dbus
    stdenv.cc.cc.lib
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/. $out/
    runHook postInstall
  '';

  # JACK and lilv (LV2) are loaded at run time, so autoPatchelf can't see them
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libjack2 lilv ]}
    )
  '';

  meta = {
    description = "Open-source DAW with an FL Studio workflow";
    homepage = "https://github.com/miskibin/synkopa";
    license = lib.licenses.agpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "synkopa";
  };
})
