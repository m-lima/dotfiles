path:
{
  lib,
  options,
  config,
  util,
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
      type = lib.types.path;
    };
  };

  config =
    let
      secretName = util.secret.mkPath path "config";
      secretsFile = config.age.secrets.${secretName}.path;
    in
    lib.mkIf cfg.enable {
      age.secrets = {
        ${secretName} = {
          rekeyFile = cfg.secretsFile;
          path = "/etc/wpa_supplicant/secrets.env";
          owner = "wpa_supplicant";
          symlink = false;
        };
      };

      networking.wireless = {
        inherit secretsFile;
        inherit (cfg) networks;
        enable = true;
        userControlled = true;
      };
    };
}
