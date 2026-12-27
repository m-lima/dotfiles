path:
{
  lib,
  config,
  util,
  pkgs,
  rootDir,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  celo = config.celo.modules;
  userName = celo.core.user.userName;
in
{
  options = util.mkOptions path {
    overrides = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.either secrets.type (lib.types.attrsOf (lib.types.attrsOf lib.types.str))
      );
      description = ''
        Override a location gitconfig.
        If an attribute set is passed, the entries will become a literal configuration file.
        If a path is passed, it is interpreted as an agenix secret.'';
      example = {
        "~/secret" = secrets.git.foo;
        "~/literal" = {
          user = {
            email = "other@email";
          };
        };
      };
      default = { };
    };
  };

  config =
    let
      md5 = builtins.hashString "md5";
    in
    lib.mkIf cfg.enable {
      environment.systemPackages = [ pkgs.git ];

      home-manager = util.given.home config {
        xdg.configFile =
          let
            toConfigFile = name: "git/${md5 name}";
            mapAttrsToLines = mapper: attrs: builtins.concatStringsSep "\n" (lib.mapAttrsToList mapper attrs);
            parseOption = key: value: "${key} = ${value}";
            parseOptions = mapAttrsToLines parseOption;
            parseSection = key: value: ''
              [${key}]
              ${parseOptions value}
            '';
            parseSections = mapAttrsToLines parseSection;
            filterLiteral = lib.filterAttrs (_: v: !secrets.isSecret v);
            intoXdgEntry = key: value: {
              name = "${toConfigFile key}";
              value = {
                text = parseSections value;
              };
            };
            createConfigs = overrides: lib.mapAttrs' intoXdgEntry (filterLiteral overrides);
            ensureTrailingSlash = path: if lib.hasSuffix "/" path then path else path + "/";
            intoInclude =
              key: value:
              ''
                [includeIf "gitdir:${ensureTrailingSlash key}"]
                	path = ''
              + (
                if secrets.isSecret value then
                  "${config.age.secrets.${value.name}.path}"
                else
                  "${(util.xdg config).abs "configHome"}/${toConfigFile key}"
              );
            includeOverrides = mapAttrsToLines intoInclude;
          in
          {
            "git/config".text =
              builtins.readFile /${rootDir}/../git/config/gitconfig
              + (lib.optionalString config.celo.modules.services.ssh.enable (
                builtins.readFile /${rootDir}/../git/config/sign
              ))
              + (includeOverrides cfg.overrides);
            "git/ignore".text = builtins.readFile /${rootDir}/../git/config/ignore;
          }
          // (createConfigs cfg.overrides);

        programs = lib.mkIf celo.programs.zsh.enable {
          zsh.initContent = util.extractCompdef (
            builtins.readFile /${rootDir}/../zsh/config/programs/git.zsh
          );
        };
      };

      programs = lib.mkIf celo.programs.zsh.enable {
        zsh.interactiveShellInit = builtins.readFile /${rootDir}/../zsh/config/programs/git.zsh;
      };

      age.secrets = lib.mapAttrs' (key: value: {
        name = value.name;
        value = {
          file = value.path;
          owner = userName;
        };
      }) (lib.filterAttrs (_: secrets.isSecret) cfg.overrides);
    };
}
