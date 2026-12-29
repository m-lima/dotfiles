path:
{
  lib,
  options,
  config,
  util,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
in
{
  options = util.mkOptions path {
    description = "WiFi support via wpa_supplicant";

    networks = options.networking.wireless.networks;

    secretsFile = lib.mkOption {
      description = "Path to age encrypted file with network secrets";
      type = secrets.type;
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets = {
      ${cfg.secretsFile.name} = {
        file = cfg.secretsFile.path;
        path = "/etc/wpa_supplicant/secrets.env";
        owner = "wpa_supplicant";
        symlink = false;
      };
    };

    networking.wireless = {
      inherit (cfg) networks;
      secretsFile = config.age.secrets.${cfg.secretsFile.name}.path;
      enable = true;
      userControlled = true;
    };
  };
}
