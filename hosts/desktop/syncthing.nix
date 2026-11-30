{ config, lib, pkgs, ... }:
{
  services = {
    syncthing = {
      enable = true;
      user = "jasshank";
      dataDir = "/home/jasshank/core/src/syncthing";
      settings = {
        devices = { 
          "laptop" = { 
            id = "KMWIVTC-G5CMA6D-QITJ7BD-XI7UK63-L2BPQHR-5QY3H2T-V2SBCGN-5ROORAO";
          };
          "mobile" = { 
            id = "KYLZSPC-TMXWICL-E5LLABP-IN7KQQY-LAACVAZ-FHIRDCJ-45V3J57-2QAMGA5";
          };
          "cube" = { 
            id = "2XFBDKJ-FUIVJHU-667BKO5-DOUDLBK-TIAIBMY-7HE5APC-3VIEQUL-QC6SCQA";
          };
          "paddy" = {
              id = "7WASFLL-GCRWCXH-TAHIVQ2-Q4XJF7I-LSLMDRE-IZQQHLQ-E4SLD52-W7R32AE";
          };
        };
        folders = {
          "Notes" = {
            path = "/home/jasshank/notes";
            devices = [ "laptop" "mobile" "cube" "paddy" ];
          };
          "Projects" = {
            path = "/home/jasshank/proj";
            devices = [ "laptop" "cube" ];
          };
          "Work" = {
            path = "/home/jasshank/work";
            devices = [ "laptop" "cube" "paddy" ];
          };
          "Documents" = {
            path = "/home/jasshank/defaults/Documents/";
            devices = [ "laptop" "cube" "paddy" ];
          };
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 8384 22000 ];
  networking.firewall.allowedUDPPorts = [ 22000 21027 ];
}
