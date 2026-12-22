{
  config,
  ...
}:
{
  imports = [ ./hardware-configuration.nix ];

  celo = {
    profiles = {
      system.enable = true;
      base.enable = true;
      core.enable = true;
      dev.enable = true;
      disko.enable = true;
    };

    modules = {
      core = {
        disko = {
          device = "/dev/vda";
          swap = "1G";
        };
        system = {
          timeZone = "Europe/Amsterdam";
          stateVersion = "24.05";
        };
      };
      services = {
        keyring.enable = true;
        mdns.enable = true;
        ssh.enable = true;
      };
      programs = {
        skull.enable = true;
        zsh.simpalt.symbol = "μ";
      };
    };
  };
}
