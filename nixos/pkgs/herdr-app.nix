{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  libxcb,
  libxkbcommon,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  vulkan-loader,
  wayland,
  libGL,
  herdr-core,
}:
let
  version = "0.1.21";
  runtimeLibraries = [
    libxcb
    libxkbcommon
    libx11
    libxcursor
    libxi
    libxrandr
    vulkan-loader
    wayland
    libGL
  ];
in
stdenv.mkDerivation {
  pname = "herdr-app";
  inherit version;

  src = fetchurl {
    url = "https://releases.herdr.dev/app/${version}/herdr-app-linux-x86_64.tar.gz";
    hash = "sha256-vNUFWyMJJozdnn+ktt36Pjq8XG/7Ez3L5hzqRKSlHTU=";
  };

  nativeBuildInputs = [ autoPatchelfHook makeWrapper copyDesktopItems ];
  buildInputs = runtimeLibraries ++ [ stdenv.cc.cc.lib ];
  dontStrip = true;

  desktopItems = [(makeDesktopItem {
    name = "herdr-app";
    desktopName = "Herdr";
    exec = "herdr-app";
    icon = "herdr-app";
    categories = [ "Development" ];
    startupWMClass = "herdr-app";
  })];

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-app "$out/bin/herdr-app"
    install -Dm644 herdr-app.svg "$out/share/icons/hicolor/scalable/apps/herdr-app.svg"
    install -Dm644 LICENSE "$out/share/licenses/herdr-app/LICENSE"
    install -Dm644 THIRD-PARTY-NOTICES "$out/share/licenses/herdr-app/THIRD-PARTY-NOTICES"
    wrapProgram "$out/bin/herdr-app" \
      --prefix PATH : ${lib.makeBinPath [ herdr-core ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibraries} \
      --set HERDR_APP_NO_UPDATE 1
    runHook postInstall
  '';

  meta = {
    description = "Desktop interface for the Herdr Core terminal runtime";
    homepage = "https://herdr.dev/";
    license = lib.licenses.asl20;
    mainProgram = "herdr-app";
    platforms = [ "x86_64-linux" ];
  };
}
