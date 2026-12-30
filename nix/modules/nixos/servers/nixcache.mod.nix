path:
{
  lib,
  config,
  util,
  pkgs,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  nginx = util.nginx path config;
  host = config.celo.host.id;
  secret = secrets.age.nix.cacheKey.${host};
in
{
  imports = nginx.server {
    name = "nix";
    extras = [
      (nginx.extras.proxy {
        socket = config.services.nix-serve.port;
      })
    ];
  };

  options = util.mkOptionsEnable path;

  config = lib.mkIf cfg.enable {
    age.secrets = {
      ${secret.name} = {
        file = secret.path;
      };
    };

    nix.settings."trusted-users" = [
      "root"
      config.celo.modules.core.user.userName
    ];

    services.nix-serve = {
      enable = true;
      package = pkgs.nix-serve-ng;
      secretKeyFile = config.age.secrets.${secret.name}.path;
    };
  };
}
