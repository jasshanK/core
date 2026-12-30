{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  hideOpenCodeSidebar = pkgs.writeShellApplication {
    name = "hide-opencode-sidebar";
    runtimeInputs = [ pkgs.coreutils pkgs.jq ];
    text = ''
      cliConfig=$1
      if [[ -f "$cliConfig" ]] && jq -e '.session.sidebar == "hide"' "$cliConfig" >/dev/null; then
        exit 0
      fi

      tmp=$(mktemp "$cliConfig.XXXXXX")
      trap 'rm -f -- "$tmp"' EXIT
      if [[ -f "$cliConfig" ]]; then
        jq '.session.sidebar = "hide"' "$cliConfig" > "$tmp"
      else
        jq -n '.session.sidebar = "hide"' > "$tmp"
      fi
      mv -T -- "$tmp" "$cliConfig"
    '';
  };
in
{
  imports = [
    ./neovim.nix
    ./firefox.nix
    ./dunst.nix
    ./user_packages.nix
  ];

  nixpkgs = {
    config = {
      allowUnfree = true;
      allowBroken = true;
      # Workaround for https://github.com/nix-community/home-manager/issues/2942
      allowUnfreePredicate = _: true;
    };
  };

  home = {
    username = "jasshank";
    homeDirectory = "/home/jasshank";
  };

  xdg.userDirs = {
    enable = true;
    setSessionVariables = false;
    desktop = "/home/jasshank/defaults/Desktop";
    documents = "/home/jasshank/defaults/Documents";
    download = "/home/jasshank/defaults/Downloads";
    templates = "/home/jasshank/defaults/Templates";
    publicShare = "/home/jasshank/defaults/Public";
    music = "/home/jasshank/defaults/media/Music";
    pictures = "/home/jasshank/defaults/media/Pictures";
    videos = "/home/jasshank/defaults/media/Videos";
  };

  programs.home-manager.enable = true;

  xdg.configFile."herdr/config.toml".text = ''
    onboarding = false

    [ui]
    tab_bar_position = "bottom"

    [ui.sidebar.agents]
    rows = [["state_icon", "workspace", "tab"], ["agent", "state_text"]]

    [ui.sidebar.spaces]
    rows = [["state_icon", "workspace"], ["branch", "git_status"]]

    [ui.toast]
    delivery = "system"

    [ui.sound]
    enabled = true
  '';

  # Herdr 0.9.4 installs into ~/.config/opencode and merges existing preferences.
  home.activation.herdrOpenCode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg "${config.home.homeDirectory}/.config/opencode"}
    run ${lib.getExe inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default} integration install opencode
  '';

  # Keep cli.json writable so OpenCode can still toggle the sidebar.
  home.activation.openCodeSidebar = lib.hm.dag.entryAfter [ "herdrOpenCode" ] ''
    run ${lib.getExe hideOpenCodeSidebar} ${lib.escapeShellArg "${config.home.homeDirectory}/.config/opencode/cli.json"}
  '';

  gtk = {
    enable = true;
    gtk4.theme = null;
    theme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-gtk-theme;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "jasshanK";
      email = "jasshank@gmail.com";
      signingkey = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      gpg.format = "ssh";
      commit.gpgsign = true;
      tag.gpgsign = true;
    };

    lfs.enable = true;
  };

  systemd.user.startServices = "sd-switch";
  xsession.enable = true;

  home.stateVersion = "23.11";
}
