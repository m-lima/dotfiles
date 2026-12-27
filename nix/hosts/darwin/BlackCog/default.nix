{ secrets, ... }:
{
  celo = {
    profiles = {
      system.enable = true;
      base.enable = true;
      core.enable = true;
      dev.enable = true;
      kube.enable = true;
      ui.enable = true;
    };

    modules = {
      core = {
        darwin.enable = true;
        home = {
          stateVersion = "26.05";
        };
        system = {
          timeZone = "Europe/Amsterdam";
          stateVersion = 6;
        };
      };
      programs = {
        nixshell.enable = true;
        nali = {
          entries = {
            cd = "~/code";
            nx = "~/code/dotfiles/nix";
            cg = "~/code/cog";
            dw = "~/Downloads";
            cc = "~/CeloCloud";
            mc = "~/Misc";
          };
        };
        neovim = {
          lsps = {
            kotlin.enable = true;
            metals.enable = true;
          };
          plugins = {
            strudel.enable = true;
          };
        };

        git = {
          overrides = {
            "~/code/cog" = secrets.age.git.config.cog;
          };
        };

        ai = {
          claude.enable = true;
          cursor.enable = true;
        };

        skull.enable = true;
        endgame.enable = true;
        zsh.simpalt.symbol = "◉";

        bazel.enable = true;
        coreutils.enable = true;
        msaler.enable = true;
        nmap.enable = true;
        pstree.enable = true;
        yq.enable = true;

        ui = {
          blank.enable = true;
          rustdesk.enable = true;
          slack.enable = true;
          idea.enable = true;

          creation = {
            inkscape.enable = true;
          };
        };
      };

      services = {
        tailscale.enable = true;
        ssh = {
          enable = true;
          listen = false;
          extraKeys = [
            {
              private = secrets.age.ssh.id.cog.ed25519.BlackCog;
              public = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGNm7PXXhjApR0VmJgipfkNv4muS75kRyLAVwK63SPf7";
            }
          ];
          extraHosts = {
            "cog.github.com" = {
              HostName = "github.com";
              User = "git";
              IdentityFile = "~/.ssh/ssh_id_cog_ed25519";
              IdentitiesOnly = true;
            };
            "coal coalt" = {
              HostName = "100.64.0.4";
            };
            "coall" = {
              HostName = "100.64.0.6";
              User = "root";
            };
            "titan titant" = {
              HostName = "100.64.0.5";
            };
            "titanl" = {
              HostName = "100.64.0.7";
              User = "root";
            };
            "coalt titant" = {
              RequestTTY = true;
              RemoteCommand = "tmux new -A";
            };
          };
        };
      };
    };
  };
}
