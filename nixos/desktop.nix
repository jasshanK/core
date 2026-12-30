{ config, pkgs, ... }:
{
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  services.xserver = {
    enable = true;
    xkb.layout = "us";

    desktopManager.xterm.enable = false;

    displayManager.startx = {
      enable = true;
      generateScript = true;
    };

    windowManager.dwm = {
      enable = true;
      extraSessionCommands = ''
        ${pkgs.autorandr}/bin/autorandr --change
      '';
    };
  };

  programs.slock.enable = true;
  # Home Manager's dconf activation needs the dconf D-Bus service.
  programs.dconf.enable = true;
  services.autorandr.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # DWM and dmenu custom build
  nixpkgs.overlays = [
    (final: prev: {
      dwm = prev.dwm.overrideAttrs (old: {
        src = ./../src/dwm;
        patches = [
          ./../src/suckless_patches/dwm-status2d-6.3.diff
        ];
      });
      dmenu = prev.dmenu.overrideAttrs (old: { 
        src = ./../src/dmenu;
      });
    })
  ];

  # status bar init
  systemd.user.services.status_bar = {
    enable = true;
    description = "service for dwm status bar";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    path = with pkgs; [
      xsetroot
      config.services.pipewire.wireplumber.package
      networkmanager
      gawk
      iproute2
    ];
    serviceConfig = {
      Type="simple";
      PassEnvironment = "DISPLAY";
      ExecStart = "/home/jasshank/core/src/scripts/bar.sh";
      Restart = "on-failure";
    };
  };

  environment.systemPackages = with pkgs; [
    dmenu
    alsa-utils
    (writeShellApplication {
      name = "screenshot-menu";
      runtimeInputs = [ coreutils dmenu libnotify maim xclip xdg-user-dirs xdotool ];
      text = builtins.readFile ../src/scripts/screenshot-menu.sh;
    })
  ];
}
