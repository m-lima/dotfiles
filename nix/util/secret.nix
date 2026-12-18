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
    if builtins.hasAttr "decrypt" builtins then
      let
        # TODO: This is to avoid redoing ragenix to treat the lazy path copying (https://releases.nixos.org/nix/nix-2.35.1/manual/release-notes/rl-2.35.html)
        materializeSecret =
          path:
          /.
          + builtins.unsafeDiscardStringContext (
            builtins.path {
              inherit path;
              name = builtins.baseNameOf (toString path);
            }
          );
        result = builtins.decrypt /${builtins.toPath config.ragenix.key} (materializeSecret secret);
      in
      if builtins.hasAttr "ok" result then
        builtins.trace "ragenix: Decrypted ${secret}" [
          result.ok
        ]
      else
        builtins.warn "${result.err}. Skipping ${secret}" [ ]
    else
      builtins.warn "Ragenix is not yet initialized. Skipping ${secret}" [ ];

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
