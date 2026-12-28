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
  host = config.celo.host.id;
  keypairType = lib.types.submodule {
    options = {
      private = lib.mkOption {
        type = secrets.type;
        description = "Private side of the key. Should be agenix encrypted";
      };
      public = lib.mkOption {
        type = lib.types.singleLineStr;
        description = "Public side of the key. Should be the literal value to be copied with the `<name_of_private_key>.pub`";
      };
    };
  };
  removeSuffix =
    suffix: name: if lib.hasSuffix suffix name then lib.strings.removeSuffix suffix name else name;
in
{
  options = util.mkOptions path {
    listen = lib.mkEnableOption "listen for SSH connections" // {
      default = true;
    };

    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.singleLineStr;
      default = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJWz+qMP0BBpeBLzCCHxr4wLSNz8rGZpPvhoppP6zegF lima@silver"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHbQEGzU+WY8GwNy5Xwyx9BbyQvUhZ5yC4RNngB/pJeX celo@silverPhone"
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

    authorizeNixHosts = lib.mkEnableOption "add known Nix hosts as authorized keys" // {
      default = true;
    };

    extraKeys = lib.mkOption {
      type = lib.types.listOf keypairType;
      description = ''
        List of additional keypairs.
        The private and public side must share the same name, with different extensions.
        It is important to use a name recognizable by OpenSSH'';
      example = [
        {
          private = path.to.key.age;
          public = builtins.readFile ./path/to/key.pub;
        }
      ];
      default = [ ];
    };

    extraHosts = (options.home-manager.users.type.getSubOptions [ ]).programs.ssh.settings;
  };

  config =
    let
      listToAttrs = mapper: list: builtins.listToAttrs (map mapper list);
    in
    lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = builtins.hasAttr "*" cfg.extraHosts == false;
          message = "Cannot use '*' as an extra host";
        }
      ];

      services.openssh = lib.mkIf cfg.listen {
        enable = true;
      };

      users =
        let
          authorizedKeys =
            cfg.authorizedKeys
            ++ (lib.optionals cfg.authorizeNixHosts (
              map builtins.readFile (
                lib.flatten (
                  lib.mapAttrsToList (k: v: lib.optional (v == "regular" && lib.hasSuffix ".pub" k) ./keys/${k}) (
                    builtins.readDir ./keys
                  )
                )
              )
            ));
        in
        lib.mkIf (authorizedKeys != [ ]) {
          users =
            if user.enable then
              {
                ${user.userName} = {
                  openssh.authorizedKeys.keys = authorizedKeys;
                };
              }
            else
              {
                root = {
                  openssh.authorizedKeys.keys = authorizedKeys;
                };
              };
        };

      age.secrets = lib.mkMerge [
        (lib.mkIf home.enable {
          ${sshSecrets.id.${user.userName}.ed25519.${host}.name} = {
            file = sshSecrets.id.${user.userName}.ed25519.${host}.path;
            path = "${user.homeDirectory}/.ssh/id_ed25519";
            owner = user.userName;
            symlink = false;
          };
          ${sshSecrets.hosts.name} = {
            file = sshSecrets.hosts.path;
            mode = "444";
            owner = user.userName;
          };
        })
        (listToAttrs (key: {
          name = key.private.name;
          value = {
            file = key.private.path;
            path = "${user.homeDirectory}/.ssh/${removeSuffix "_${host}" key.private.name}";
            owner = user.userName;
            symlink = false;
          };
        }) cfg.extraKeys)
      ];

      home-manager = util.given.home config {
        home.file = {
          ".ssh/id_ed25519.pub".source = ./keys/${host}.pub;
        }
        // (listToAttrs (key: {
          name = ".ssh/${removeSuffix "_${host}" key.private.name}.pub";
          value = {
            text = key.public;
          };
        }) cfg.extraKeys);

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = [ config.age.secrets.${sshSecrets.hosts.name}.path ];
          settings = cfg.extraHosts // {
            "*" = {
              userKnownHostsFile = "${xdg.abs "dataHome"}/ssh/known_hosts";
            };
          };
        };
      };
    };
}
