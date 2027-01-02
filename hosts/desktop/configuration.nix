{ inputs, pkgs, pkgsUnstable, ... }:

{
  imports =
    [ 
    /etc/nixos/hardware-configuration.nix
    ./bootloader.nix
    ./gpu.nix
    ./syncthing.nix
    ./filesystem.nix
    ./nebula.nix
    ./strata.nix
    ./../../nixos/virtualisation.nix
    ./../../nixos/editor.nix
    ./../../nixos/fonts.nix
    ./../../nixos/user.nix
    ./../../nixos/desktop.nix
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

  # Keep Herdr Core reachable after logging out of the desktop session.
  users.users.jasshank.linger = true;

  environment.systemPackages = [
    (pkgs.callPackage ../../nixos/pkgs/herdr-app.nix {
      herdr-core = pkgs.callPackage ../../nixos/pkgs/herdr-core.nix { };
    })
  ];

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

  nixpkgs.config.allowUnfree = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.firewall.allowedUDPPorts = [ 25565 ];
  networking.firewall.allowedTCPPorts = [ 25565 ];

  system.stateVersion = "23.05";
}
