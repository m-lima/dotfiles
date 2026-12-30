path:
{
  lib,
  config,
  util,
  pkgs,
  inputs,
  rootDir,
  ...
}:
let
  cfg = util.getOptions path config;
  agenix = inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options = util.mkOptions path {
    identityPath = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "Path to a private key to use as identity for decryption";
      example = "/etc/ssh/ssh_host_ed25519_key";
      default =
        if util.given.impermanenceActive config then
          "${config.celo.modules.core.disko.mounts.persist.mountpoint}/etc/ragenix/key"
        else
          "/etc/ragenix/key";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ agenix.default ];
    age.identityPaths = [ cfg.identityPath ];
  };
}
