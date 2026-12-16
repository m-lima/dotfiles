{
  config,
  util,
  ...
}:
{
  imports = [ ./hardware-configuration.nix ];

  celo = {
    profiles = {
      system.enable = true;
      base.enable = true;
      core.enable = true;
      disko.enable = true;
    };

    modules = {
      core = {
        disko = {
          device = "/dev/sda";
          legacy = true;
          luks = true;
          swap = "8G";
        };
        dropbear = {
          enable = true;
          hostKey = ./_secrets/core/dropbear/hostKey.age;
          port = util.secret.rage.orElse config ./_secrets/core/dropbear/port.rage 22;
        };
        impermanence = {
          retain.user.directories = [
            "code"
            "bin"
            "git"
          ];
        };
        system = {
          timeZone = "Europe/Amsterdam";
          stateVersion = "24.05";
        };
        user = {
          userName = "kinto";
          motd = ''
            [34m     _       _
             ___|_|_____| |_ _ _ ___
            |   | |     | . | | |_ -|
            |_|_|_|_|_|_|___|___|___|
            [m'';
        };
      };
      servers = {
        nginx = {
          enable = true;
          tls = true;
          baseHost = util.secret.rage.mkIf config ./_secrets/servers/nginx/baseHost.rage;
        };
        endgame = {
          enable = true;
          key = ./_secrets/servers/endgame/key.age;
        };
        cloud.enable = true;
        elo.enable = true;
        grafo.enable = true;
        ipe.enable = true;
        nixcache.enable = true;
        passer = {
          enable = true;
          extraDomains = util.secret.rage.mkIf config ./_secrets/servers/passer/domains.rage;
        };
        rando.enable = true;
        skull.enable = true;
        static.enable = true;
        criscelo = util.secret.rage.mkMapIf config ./_secrets/servers/criscelo/domain.rage (domain: {
          inherit domain;
          enable = true;
        });
      };
      services = {
        adguard.enable = true;
        headscale = {
          enable = true;
          nameservers = [
            "100.64.0.1"
            "fd7a:115c:a1e0::1"
          ];
        };
        tailscale = {
          enable = true;
          exitNode = true;
        };
        postgres = {
          enable = true;
          subvolume = false;
        };
        rustdesk = {
          enable = true;
          host = util.secret.rage.mkIf config ./_secrets/services/rustdesk/host.rage;
        };
        ssh = {
          enable = true;
          ports = util.secret.rage.mkIf config ./_secrets/services/ssh/ports.rage;
          totp = ./_secrets/services/ssh/totp.age;
        };
      };
      programs = {
        direnv.enable = true;
        nixshell.enable = true;
        zsh.simpalt.symbol = "ɳ";
      };
    };
  };

  boot.loader.grub.configurationLimit = 5;
}
