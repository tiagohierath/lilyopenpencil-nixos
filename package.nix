{ lib
, appimageTools
, fetchurl
, glib-networking
, gsettings-desktop-schemas
, libsecret
, libsoup_3
, webkitgtk_4_1
}:

let
  pname = "openpencil";
  version = "0.18.0";

  src = fetchurl {
    url = "https://github.com/open-pencil/open-pencil/releases/download/v${version}/OpenPencil_${version}_amd64.AppImage";
    hash = "sha256-DHXXfbtV0COqgud7yLG7CRtP/OSuHDBQPYF0Y0V9E5I=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = _: [
    glib-networking
    gsettings-desktop-schemas
    libsecret
    libsoup_3
    webkitgtk_4_1
  ];

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/usr/share/applications/OpenPencil.desktop \
      $out/share/applications/openpencil.desktop
    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/32x32/apps/OpenPencil.png \
      $out/share/icons/hicolor/32x32/apps/openpencil.png
    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/128x128/apps/OpenPencil.png \
      $out/share/icons/hicolor/128x128/apps/openpencil.png
    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/256x256@2/apps/OpenPencil.png \
      $out/share/icons/hicolor/256x256@2/apps/openpencil.png
    substituteInPlace $out/share/applications/openpencil.desktop \
      --replace-fail 'Exec=OpenPencil %U' "Exec=$out/bin/openpencil %U" \
      --replace-fail 'Icon=OpenPencil' 'Icon=openpencil'
  '';

  meta = {
    description = "Local-first design editor";
    homepage = "https://openpencil.dev/";
    license = lib.licenses.mit;
    mainProgram = "openpencil";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
