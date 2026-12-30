{ ... }:

{
  services.nebula.networks.network = {
    enable = true;

    ca = /var/lib/nebula/ca.crt;
    cert = /var/lib/nebula/desktop.crt;
    key = /var/lib/nebula/desktop.key;
    
    isLighthouse = false;
    
    staticHostMap = {
      "192.168.252.1" = [ "172.104.185.56:4242" ];
    };

    settings = {
      lighthouse = {
        am_lighthouse = false;
        interval = 60;
        hosts = [ "192.168.252.1" ];
      };
      
      firewall = {
        outbound = [
          { port = "any"; proto = "any"; host = "any"; }
        ];
        inbound = [
          { port = "any"; proto = "any"; host = "any"; }
        ];
      };
    };
  };

  services.openssh = {
    enable = true;
    startWhenNeeded = false;
    openFirewall = false;
    listenAddresses = [{ addr = "192.168.252.3"; port = 22; }];
    authorizedKeysInHomedir = true;

    settings = {
      AuthenticationMethods = "publickey";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "jasshank" ];
    };
  };

  systemd.services.sshd = {
    wants = [ "nebula@network.service" ];
    after = [ "nebula@network.service" ];
  };

  networking.firewall.interfaces."nebula.network".allowedTCPPorts = [ 22 8080 ];
  networking.firewall.allowedUDPPorts = [ 4242 ];
}
