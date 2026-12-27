{
  config,
  secrets,
  ...
}:
{
  celo = {
    profiles = {
      system.enable = true;
      base.enable = true;
      core.enable = true;
      creation.enable = true;
      dev.enable = true;
      disko.enable = true;
      ui.enable = true;
    };

    modules = {
      core = {
        disko = {
          device = "/dev/nvme0n1";
          luks = true;
          swap = "8G";
        };
        dropbear = {
          enable = true;
          hostKey = ./_secrets/core/dropbear/hostKey.age;
          tailscale = ./_secrets/core/dropbear/tailscale.age;
        };
        system = {
          timeZone = "Europe/Amsterdam";
          stateVersion = "24.05";
        };
      };
      hardware = {
        bluetooth.enable = true;
        sound = {
          enable = true;
          persist = true;
        };
        staticip = {
          enable = true;
          interface = "wlp3s0";
          ip = "10.0.0.11";
          gateway = "10.0.0.1";
          nameservers = [ "10.0.0.10" ];
          boot = {
            enable = true;
            initrdModules = [
              "ccm"
              "ctr"
              "rtw89_8852be"
            ];
            wifi = true;
          };
        };
        wifi = {
          enable = true;
          networks = config.ragenix.decrypt ./_secrets/hardware/wifi/networks.rage;
          secretsFile = ./_secrets/hardware/wifi/config.age;
        };
      };
      servers = {
        nginx = {
          enable = true;
          baseHost = config.ragenix.decrypt ./_secrets/servers/nginx/baseHost.rage;
          bindAddress = "100.64.0.4";
        };
        jelly = {
          enable = true;
          hardwareAcceleration = "intel-modern";
          websockets = true;
        };
        grafo = {
          enable = true;
          disableAuth = true;
        };
        torr.enable = true;
        static.enable = true;
      };
      services = {
        ipifier.enable = true;
        ssh = {
          enable = true;
          extraKeys = [
            {
              private = secrets.age.ssh.id.cog.ed25519.coal;
              public = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKCte0ePPVoOWJ0OdakHjmYX+9jYTajN+jFdF2Gk/uBk";
            }
          ];
          extraHosts = {
            "cog.github.com" = {
              HostName = "github.com";
              User = "git";
              IdentityFile = "~/.ssh/ssh_id_cog_ed25519";
              IdentitiesOnly = true;
            };
            "titan titant titanl" = {
              HostName = "10.0.0.10";
            };
            "titant" = {
              RequestTTY = true;
              RemoteCommand = "tmux new -A";
            };
            "titanl" = {
              User = "root";
              UserKnownHostsFile = "/dev/null";
              StrictHostKeyChecking = "no";
            };
          };
        };
        tailscale.enable = true;
        wifidog = {
          enable = true;
          target = "10.0.0.1";
        };
      };
      programs = {
        nixshell.enable = true;
        git = {
          overrides = {
            "~/code/cog" = secrets.age.git.config.cog;
          };
        };
        nali = {
          entries = {
            cd = "~/code";
            nx = "~/code/dotfiles/nix";
            cg = "~/code/cog";
            dw = "~/Downloads";
            cc = "~/CeloCloud";
          };
        };
        playerctl.enable = true;
        skull.enable = true;
        endgame.enable = true;
        zsh.simpalt.symbol = "₵";
        ui = {
          kde = {
            enable = true;
            insomnia = true;
          };
          games = {
            steam.enable = true;
          };
          slack.enable = true;
        };
        waker = {
          enable = true;
          hosts = {
            titan = {
              mac = "60:45:cb:9b:37:b0";
              ip = "10.0.0.10";
            };
          };
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = config.ragenix.decrypt ./_secrets/core/networking/firewall.rage;
}
