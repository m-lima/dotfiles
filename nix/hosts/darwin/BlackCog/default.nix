{
  config,
  ...
}:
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
        agenix = {
          identityPath = "${config.celo.modules.core.user.homeDirectory}/.ssh/id_ed25519";
        };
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
            "~/code/cog" = "cog.age";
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
              private = ./_secrets/services/ssh/cog_id_ed25519.age;
              public = ./_secrets/services/ssh/cog_id_ed25519.pub;
            }
          ];
          extraHosts = {
            "cog.github.com" = {
              HostName = "github.com";
              User = "git";
              IdentityFile = "~/.ssh/cog_id_ed25519";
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
