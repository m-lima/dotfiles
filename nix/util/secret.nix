{ lib }:
let
  mkPath =
    path: name:
    let
      cleanName = if lib.hasSuffix ".age" name then lib.strings.removeSuffix ".age" name else name;
    in
    builtins.concatStringsSep "." (builtins.tail (builtins.tail path)) + ".${cleanName}";

  optional =
    config: secret:
    let
      result = import (config.celo.modules.core.ragenix.decrypt secret);
    in
    if result ? ok then
      builtins.trace "ragenix: Decrypted ${secret}" [
        result.ok
      ]
    else
      builtins.warn ''
        ${result.err}
        Skipping ${secret}'' [ ];

  orElse =
    config: secret: default:
    let
      maybeSecret = optional config secret;
    in
    if builtins.length maybeSecret > 0 then builtins.head maybeSecret else default;

  require = config: secret: orElse config secret (builtins.abort "Expected ragenix to be present");

  mapOrElse =
    config: secret: mapper: default:
    let
      maybeSecret = map mapper (optional config secret);
    in
    if builtins.length maybeSecret > 0 then builtins.head maybeSecret else default;

  mkIf = config: secret: orElse config secret (lib.mkIf false { });

  mkMapIf =
    config: secret: mapper:
    mapOrElse config secret mapper (lib.mkIf false { });

in
{
  inherit mkPath;
  rage = {
    inherit
      optional
      orElse
      require
      mapOrElse
      mkIf
      mkMapIf
      ;
  };
}
