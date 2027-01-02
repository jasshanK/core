{ inputs, pkgs, pkgsUnstable, ... }:

{
  imports =
    [ 
    /etc/nixos/hardware-configuration.nix
    ./bootloader.nix
    ./power.nix
    ./gpu.nix
    ./syncthing.nix
    ./filesystem.nix
    ./nebula.nix
    ./../../nixos/virtualisation.nix
    ./../../nixos/editor.nix
    ./../../nixos/fonts.nix
    ./../../nixos/user.nix
    ./../../nixos/desktop.nix
    ./../../nixos/herdr-app.nix
    ./../../nixos/opencode.nix
    ./../../nixos/system_packages.nix
    ./../../nixos/steam.nix
    ./../../nixos/udev_rules.nix
    ./../../nixos/podman.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  home-manager = {
    extraSpecialArgs = { inherit inputs pkgsUnstable; };
    users = {
      jasshank = import ./../../home-manager/home.nix;
    };
  };

  networking.hostName = "nixos";

  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Singapore";

  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_SG.UTF-8";
    LC_IDENTIFICATION = "en_SG.UTF-8";
    LC_MEASUREMENT = "en_SG.UTF-8";
    LC_MONETARY = "en_SG.UTF-8";
    LC_NAME = "en_SG.UTF-8";
    LC_NUMERIC = "en_SG.UTF-8";
    LC_PAPER = "en_SG.UTF-8";
    LC_TELEPHONE = "en_SG.UTF-8";
    LC_TIME = "en_SG.UTF-8";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.libinput.enable = true;
  services.libinput.touchpad.disableWhileTyping = true;

  services.envfs.enable = true;

  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
  '';

  nixpkgs.config.allowUnfree = true;

  boot.kernelPackages = inputs.unstable.legacyPackages.${pkgs.system}.linuxPackages_latest;

  networking.firewall.allowedUDPPorts = [ 8888 8889 8851 8850 ];

  services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
          PasswordAuthentication = true;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = [ "jasshank" ];
          MaxAuthTries = 3;
          PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
      };
  };

  system.stateVersion = "25.11";
}
