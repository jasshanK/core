{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  toml = pkgs.formats.toml { };
  shell = lib.getExe pkgs.bashInteractive;
  herdr = inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  xdg.configFile."herdr/config.toml".source = toml.generate "herdr-tui.toml" {
    onboarding = false;
    terminal.default_shell = shell;
    ui = {
      tab_bar_position = "bottom";
      sidebar.agents.rows = [
        [ "state_icon" "workspace" "tab" ]
        [ "agent" "state_text" ]
      ];
      sidebar.spaces.rows = [
        [ "state_icon" "workspace" ]
        [ "branch" "git_status" ]
      ];
      toast.delivery = "system";
      sound.enabled = true;
    };
  };

  xdg.configFile."herdr-core/config.toml".source = toml.generate "herdr-core.toml" {
    shell = [ shell ];
  };

  # Herdr 0.9.4 installs into ~/.config/opencode and merges existing preferences.
  home.activation.herdrOpenCode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg "${config.home.homeDirectory}/.config/opencode"}
    run ${lib.getExe herdr} integration install opencode
  '';
}
