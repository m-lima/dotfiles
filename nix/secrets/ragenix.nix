{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.ragenix;
  absPathStr = lib.types.strMatching "^/[^\n]+$";
  decrypt =
    secret:
    builtins.trace "ragenix: Decrypted ${secret}" (
      import (
        pkgs.runCommand "ragenix-decrypt" {
          nativeBuildInputs = [ pkgs.rage ];
        } ''rage --decrypt --identity "${cfg.key}" "${secret}" > "$out"''
      )
    );
in
{
  options = {
    ragenix = {
      decrypt = lib.mkOption {
        type = lib.types.functionTo lib.types.anything;
        readOnly = true;
        internal = true;
        default = decrypt;
      };

      key = lib.mkOption {
        type = absPathStr;
        description = "Path to a private key to use as identity for decryption";
        default = config.celo.modules.core.agenix.identityPath;
      };
    };
  };

  config = {
    nix.settings.extra-sandbox-paths = [ "${cfg.key}?" ];
  };
}
