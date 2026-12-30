path:
{
  lib,
  config,
  util,
  pkgs,
  inputs,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  cfgNgx = config.celo.modules.servers.nginx;
  cfgSysNgx = config.services.nginx;
  endgame = inputs.endgame.module.${pkgs.stdenv.hostPlatform.system};
  host = config.celo.host.id;
in
{
  options = util.mkOptions path {
    key = lib.mkOption {
      type = lib.types.either secrets.type lib.types.singleLineStr;
      description = "Key to use for endgame encryption (cookie & state)";
    };

    clientId = lib.mkOption {
      type = lib.types.either secrets.type lib.types.singleLineStr;
      description = "OIDC client ID";
      default = secrets.age.endgame.clientId.${host};
    };

    clientSecret = lib.mkOption {
      type = lib.types.either secrets.type lib.types.singleLineStr;
      description = "OIDC client secret";
      default = secrets.age.endgame.clientSecret.${host};
    };

    discoveryUrl = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "OIDC discovey document endpoint";
      default = "https://accounts.google.com/";
    };

    sessionName = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "Name of the cookie to use for the session";
      default = "endgame";
    };

    sessionTtl = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "How long should the session last for (see https://nginx.org/en/docs/syntax.html)";
      default = "1w";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfgSysNgx.enable;
        message = "Nginx needs to be enabled for endgame";
      }
      {
        assertion = cfgNgx.tls;
        message = "HTTPS needs to be enabled for endgame";
      }
    ];

    age.secrets = lib.mkMerge [
      (lib.mkIf (secrets.isSecret cfg.key) {
        ${cfg.key.name} = {
          file = cfg.key.path;
          owner = cfgSysNgx.user;
          group = cfgSysNgx.group;
        };
      })
      (lib.mkIf (secrets.isSecret cfg.clientId) {
        ${cfg.clientId.name} = {
          file = cfg.clientId.path;
          owner = cfgSysNgx.user;
          group = cfgSysNgx.group;
        };
      })
      (lib.mkIf (secrets.isSecret cfg.clientSecret) {
        ${cfg.clientSecret.name} = {
          file = cfg.clientSecret.path;
          owner = cfgSysNgx.user;
          group = cfgSysNgx.group;
        };
      })
    ];

    services.nginx = {
      commonHttpConfig = lib.mkAfter ''
        endgame_key ${
          if secrets.isSecret cfg.key then
            "file ${config.age.secrets.${cfg.key.name}.path}"
          else
            "raw ${cfg.key}"
        };
        endgame_client_id ${
          if secrets.isSecret cfg.clientId then
            "file ${config.age.secrets.${cfg.clientId.name}.path}"
          else
            "raw ${cfg.clientId}"
        };
        endgame_client_secret ${
          if secrets.isSecret cfg.clientSecret then
            "file ${config.age.secrets.${cfg.clientSecret.name}.path}"
          else
            "raw ${cfg.clientSecret}"
        };
        endgame_discovery_url ${cfg.discoveryUrl};
        endgame_session_name ${cfg.sessionName};
        endgame_session_domain ${cfgNgx.baseHost};
        endgame_session_ttl ${cfg.sessionTtl};
        endgame_client_callback_url https://${cfg.hostName}.${cfgNgx.baseHost}/callback;
      '';

      package = pkgs.nginx.override (prev: {
        modules = prev.modules ++ [
          endgame
        ];
      });
    };
  };

  imports = (util.nginx path config).server {
    name = "auth";
    # TODO: Consider prettier global error pages
    extraConfig = domain: ''
      endgame_session_domain ${domain};
      endgame_client_callback_url https://${cfg.hostName}.${domain}/callback;
    '';
    locations = {
      "= /login" = {
        extraConfig = ''
          endgame on;
          endgame_auto_login on;
          endgame_redirect redirect;
          try_files /nonexistent @finalize-login;
        '';
      };

      "@finalize-login" = {
        extraConfig = ''
          default_type text/plain;
          return 200 'Logged In';
        '';
      };

      "= /logout" = {
        extraConfig = ''
          endgame logout;
          endgame_redirect redirect;
          try_files /nonexistent @finalize-logout;
        '';
      };

      "@finalize-logout" = {
        extraConfig = ''
          default_type text/plain;
          return 200 'Logged Out';
        '';
      };

      "= /reset" = domain: {
        extraConfig = ''
          endgame reset;
          endgame_redirect redirect https://${cfg.hostName}.${domain}/login;
        '';
      };

      "= /callback" = {
        extraConfig = "endgame callback;";
      };
    };
  };

}
