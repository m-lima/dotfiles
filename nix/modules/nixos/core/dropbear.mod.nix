path:
{
  lib,
  config,
  util,
  pkgs,
  options,
  ...
}:
let
  cfg = util.getOptions path config;
in
{
  options = util.mkOptions path {
    port = options.boot.initrd.network.ssh.port;
    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.singleLineStr;
      default = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJWz+qMP0BBpeBLzCCHxr4wLSNz8rGZpPvhoppP6zegF lima@silver"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIoQfGlWPRvuEcqapM3zOmvppowN9x+jF2LgfEl150hS celo@silvercog"
      ];
      description = ''
        A list of verbatim OpenSSH public keys that should be added to the
        user's authorized keys. The keys are added to a file that the SSH
        daemon reads in addition to the the user's authorized_keys file.
        You can combine the `keys` and
        `keyFiles` options.
        Warning: If you are using `NixOps` then don't use this
        option since it will replace the key required for deployment via ssh.
      '';
      example = [
        "ssh-rsa AAAAB3NzaC1yc2etc/etc/etcjwrsh8e596z6J0l7 example@host"
        "ssh-ed25519 AAAAC3NzaCetcetera/etceteraJZMfk3QPfQ foo@bar"
      ];
    };
    authorizeWheel = lib.mkEnableOption "add wheel users as authorized keys" // {
      default = true;
    };
    hostKey = lib.mkOption {
      description = "Path to age encrypted file with the hostKey";
      type = lib.types.path;
    };
    tailscale = lib.mkOption {
      description = "Path to age encrypted file with the tailnet config";
      type = lib.types.nullOr lib.types.path;
      default = null;
    };
  };

  config =
    let
      hostKey = util.secret.mkPath path "hostKey";
      tailscale = util.secret.mkPath path "tailscale";
    in
    lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.celo.modules.core.disko.enable && config.celo.modules.core.disko.luks;
          message = "Disko LUKS encryption is disabled";
        }
      ];

      age.secrets = {
        ${hostKey} = {
          rekeyFile = cfg.hostKey;
          path = "/etc/ssh/ssh_host_boot_ed25519_key";
          symlink = false;
        };
        ${tailscale} = lib.mkIf (cfg.tailscale != null) {
          rekeyFile = cfg.tailscale;
          path = "/etc/dropscale/tailscaled.state";
          symlink = false;
        };
      };

      boot.initrd =
        let
          tailState = "/var/lib/dropscale";
          tailStateFile = "${tailState}/tailscaled.state";
        in
        {
          secrets = lib.mkIf (cfg.tailscale != null) {
            ${tailStateFile} = config.age.secrets.${tailscale}.path;
          };

          systemd = lib.mkIf (cfg.tailscale != null) {
            extraBin =
              let
                tailscaled = pkgs.runCommand "dropscale" { } ''
                  install -Dm755 ${pkgs.tailscale}/bin/.tailscaled-wrapped $out/bin/tailscaled
                '';
              in
              {
                tailscaled = "${tailscaled}/bin/tailscaled";
                tailscale = "${tailscaled}/bin/tailscaled";
              };

            services = {
              dropscale = {
                description = "Tailscale node agent in the initrd";
                wantedBy = [ "initrd.target" ];
                after = [
                  "network-online.target"
                  "systemd-resolved.service"
                  "initrd-nixos-copy-secrets.service"
                ];
                wants = [
                  "network-online.target"
                  "systemd-resolved.service"
                  "initrd-nixos-copy-secrets.service"
                ];
                conflicts = [ "initrd-switch-root.target" ];
                before = [ "initrd-switch-root.target" ];
                unitConfig.DefaultDependencies = false;
                serviceConfig = {
                  ExecStart = lib.concatStringsSep " " [
                    "/bin/tailscaled"
                    "--tun=userspace-networking"
                    "--statedir=${tailState}"
                    "--state=${tailStateFile}"
                  ];
                  Restart = "on-failure";
                };
              };
            };
          };

          network = {
            enable = true;
            ssh = {
              enable = true;
              port = cfg.port;
              authorizedKeys = map (key: ''command="systemctl default" ${key}'') (
                cfg.authorizedKeys
                ++ (lib.optionals cfg.authorizeWheel (
                  lib.concatLists (
                    lib.mapAttrsToList (
                      name: user: if lib.elem "wheel" user.extraGroups then user.openssh.authorizedKeys.keys else [ ]
                    ) config.users.users
                  )
                ))
              );
              hostKeys = [ config.age.secrets.${hostKey}.path ];
            };
          };
        };
    };
}
