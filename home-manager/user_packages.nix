{ pkgs, pkgsUnstable, inputs, ... }:
{
  home.packages = (with pkgs; [
   # fundamentals
   ripgrep
   gnome-disk-utility
   distrobox

   # electronics 
   pulseview
   serial-studio
   sigrok-cli
   sigrok-firmware-fx2lafw
   ngspice
   minicom
   kicad

   # comms
   vesktop
   slack
   telegram-desktop

   # general apps
   zotero
   evince
   drawio
   obsidian
   onlyoffice-desktopeditors

   vscode-fhs
   claude-code

   qbittorrent

   # media
   vlc
   audacity

   obs-studio
   gromit-mpx

   # minecraft
   prismlauncher

   (pkgs.writeShellScriptBin "browser" "exec ${pkgs.firefox}/bin/firefox \"$@\"")
   (pkgs.writeShellScriptBin "telegram" "exec ${pkgs.telegram-desktop}/bin/Telegram \"$@\"")
   (pkgs.writeShellScriptBin "discord" "exec ${pkgs.vesktop}/bin/vesktop \"$@\"")
   (pkgs.writeShellScriptBin "pdf-reader" "exec ${pkgs.evince}/bin/evince \"$@\"")
   (pkgs.writeShellScriptBin "media-player" "exec ${pkgs.vlc}/bin/vlc \"$@\"")
   (pkgs.writeShellScriptBin "media-audio" "exec ${pkgs.audacity}/bin/audacity \"$@\"")
   (pkgs.writeShellScriptBin "media-obs" "exec ${pkgs.obs-studio}/bin/obs \"$@\"")
   (pkgs.writeShellScriptBin "media-pointer" "exec ${pkgs.gromit-mpx}/bin/gromit-mpx \"$@\"")
   (pkgs.writeShellScriptBin "settings-disks" "exec ${pkgs.gnome-disk-utility}/bin/gnome-disks \"$@\"")
 ]) ++ [
   # pinned to 1.9.4 (pre-2.0): nixos-25.05's package recipe, built against the
   # current pkgs so glibc matches the system's mesa (otherwise GLX fails to init)
   # - p11-kit: gnutls' pkg-config file requires it
   # - drop qt_add_lupdate: called before the target exists, breaks with newer Qt (dev-only translation tooling)
   ((pkgs.callPackage "${inputs.nixpkgs-rpi-imager}/pkgs/by-name/rp/rpi-imager/package.nix" { })
    .overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.p11-kit ];
      postPatch = (old.postPatch or "") + ''
        sed -i '/^qt_add_lupdate(/d' CMakeLists.txt
      '';
    }))
 ] ++ (with pkgsUnstable; [
   easyeda2kicad
   stm32cubemx
   rkdeveloptool
   prusa-slicer
 ]);
}
