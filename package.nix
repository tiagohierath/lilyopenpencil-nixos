{ lib
, appimageTools
, fetchurl
, version ? "0.18.0"
, hash ? "sha256-DHXXfbtV0COqgud7yLG7CRtP/OSuHDBQPYF0Y0V9E5I="
, url ? "https://github.com/open-pencil/open-pencil/releases/download/v${version}/OpenPencil_${version}_amd64.AppImage"
}:

let
  pname = "openpencil";

  src = fetchurl {
    inherit url hash;
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # The upstream AppImage already bundles WebKitGTK, JavaScriptCore, GLib
  # networking, libsoup, libsecret, and their GIO modules. Injecting host
  # copies creates a mixed runtime; this produced undefined-symbol warnings
  # from GIO modules and is a plausible source of the WebKitWebProcess loop.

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
