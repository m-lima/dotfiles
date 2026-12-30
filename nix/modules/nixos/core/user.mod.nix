path:
{
  lib,
  config,
  util,
  options,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  host = config.celo.host.id;
  user = config.celo.modules.core.user.userName;
in
{
  options = util.mkPath path {
    motd = options.users.motd;

    password = lib.mkOption {
      type = secrets.type;
      description = ''
        Age encrypted hashedpassword file.
        Generate with `mkpasswd -s | agenix -e <path>`
      '';
      default = secrets.age.password.${user}.${host};
    };
  };

  config = lib.mkIf cfg.enable (
    (util.mkPath path {
      usersDirectory = "home";
    })
    // {
      age.secrets = {
        ${cfg.password.name} = {
          file = cfg.password.path;
        };
      };

      users = {
        users = {
          ${cfg.userName} = {
            isNormalUser = true;
            hashedPasswordFile = config.age.secrets.${cfg.password.name}.path;
            extraGroups = [ "wheel" ];
          };
        };
        motd = cfg.motd;
      };
    }
  );
}
