{
  lib,
  secrets,
  flake,
}:
let
  mkPath = path: base: lib.setAttrByPath path base;

  mkSecretPath =
    path: name:
    let
      cleanName = if lib.hasSuffix ".age" name then lib.strings.removeSuffix ".age" name else name;
    in
    builtins.concatStringsSep "." (builtins.tail (builtins.tail path)) + ".${cleanName}";

  mkOptions =
    path:
    {
      description ? (lib.last path),
      ...
    }@options:
    mkPath path (
      {
        enable = lib.mkEnableOption description;
      }
      // (removeAttrs options [ "description" ])
    );

  mkOptionsEnable = path: mkOptions path { };

  getOptions = path: config: lib.getAttrFromPath path config;

  mkColorOption =
    name: default:
    lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "Color in hex for `${name}`";
      default = default;
      example = "ffa500";
    };

  xdg = config: rec {
    raw = config.home-manager.users.${config.celo.modules.core.user.userName}.xdg;
    abs = value: if builtins.isList value then lib.getAttrFromPath value raw else raw.${value};
    rel = value: lib.removePrefix "${config.celo.modules.core.user.homeDirectory}/" (abs value);
  };

  extractCompdef =
    string:
    builtins.concatStringsSep "\n" (
      builtins.filter (s: builtins.isString s && lib.hasPrefix "compdef " s) (
        builtins.split "[[:space:]]*\n[[:space:]]*" string
      )
    );

  concatAttrs = builtins.foldl' (acc: curr: acc // curr) { };

  gitRev = flake.shortRev or flake.dirtyShortRev or flake.lastModified or "unknown";

  mapDeep =
    attr: path: mapper:
    let
      field = builtins.head path;
    in
    attr
    // {
      ${field} =
        if builtins.isNull mapper then
          if builtins.length path > 2 then
            mapDeep attr.${field} (builtins.tail path) mapper
          else
            removeAttrs attr.${field} path
        else if builtins.length path > 1 then
          mapDeep attr.${field} (builtins.tail path) mapper
        else if builtins.isFunction mapper then
          mapper attr.${field}
        else
          mapper;
    };

  given = import ./given.nix { inherit lib; };
  load = import ./load.nix { inherit lib; };
  systemd = import ./systemd.nix { inherit lib; };
  sgr = import ./sgr.nix;
in
{
  inherit
    mkPath
    mkSecretPath
    mkOptions
    mkOptionsEnable
    getOptions
    mkColorOption
    xdg
    extractCompdef
    concatAttrs
    gitRev
    mapDeep

    given
    load
    systemd
    sgr
    ;
  nginx = import ./nginx.nix {
    inherit
      lib
      secrets
      mkPath
      getOptions
      ;
  };
}
