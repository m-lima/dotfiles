path:
{
  lib,
  config,
  options,
  util,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  xdg = util.xdg config;
  sshSecrets = secrets.age.ssh;
  home = config.celo.modules.core.home;
  user = config.celo.modules.core.user;
  userGroup = config.users.users.${user.userName}.group;
  impermanence = config.celo.modules.core.impermanence;
  hasTotp = builtins.isPath cfg.totp;
in
{
  options = util.mkPath path {
    ports = options.services.openssh.ports;

    totp = lib.mkOption {
      type = lib.types.nullOr secrets.type;
      default = null;
      description = ''
        Agenix encrypted file for the TOTP configuration.
        Can be generated with `nix-shell -p google-authenticator --run google-authenticator`.

        Recommended settings:
        * Enable rate-limit
        * Disable timeskew compensation
        * Disable reuse
      '';
    };

    sshguard = lib.mkEnableOption "SSH guard" // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    services = {
      openssh = lib.mkIf cfg.listen {
        ports = cfg.ports;
        settings = {
          PasswordAuthentication = false;
        }
        // (lib.optionalAttrs hasTotp {
          KbdInteractiveAuthentication = true;
        });
      };
      sshguard = lib.mkIf cfg.sshguard {
        enable = true;
        services = lib.mkAfter [ "sshd-session" ];
      };
    };

    security.pam.services.sshd = lib.mkIf hasTotp {
      googleAuthenticator.enable = true;
      unixAuth = lib.mkForce true;
    };

    environment.persistence = util.given.impermanence config {
      global.files = [
        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_rsa_key.pub"
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"
      ];

      home.directories = [ "${xdg.rel "dataHome"}/ssh" ];
    };

    systemd = lib.mkIf impermanence.enable {
      tmpfiles.rules = [ "d ${user.homeDirectory}/.ssh 0755 ${user.userName} ${userGroup}" ];
    };

    age.secrets = lib.mkMerge [
      (lib.mkIf home.enable {
        ${sshSecrets.id.${user.userName}.ed25519.${config.celo.host.id}.name} = {
          group = userGroup;
        };
        ${sshSecrets.hosts.name} = {
          group = userGroup;
        };
      })
      (lib.mkIf hasTotp {
        ${cfg.totp.name} = hasTotp {
          file = cfg.totp.path;
          owner = user.userName;
          group = userGroup;
          path = "${user.homeDirectory}/.google_authenticator";
          symlink = false;
        };
      })
    ];
  };
}
