path:
{
  lib,
  config,
  pkgs,
  util,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  cfgNgx = config.celo.modules.servers.nginx;
  nginx = util.nginx path config;
  name = "vepeene";
  dnsSecret = util.mkSecretPath path "dns";
in
{
  imports = nginx.server {
    inherit name;
    extras = [
      (nginx.extras.proxy {
        socket = cfg.port;
        ws = true;
      })
    ];
  };

  options = util.mkOptions path {
    port = lib.mkOption {
      type = lib.types.port;
      description = "Port to serve the headscale control plane";
      default = 3748;
    };
    nameservers = lib.mkOption {
      type = lib.types.nonEmptyListOf lib.types.singleLineStr;
      description = "DNS resolvers to use with headscale";
      default = [
        "1.1.1.1"
        "1.0.0.1"
        "2606:4700:4700::1111"
        "2606:4700:4700::1001"
      ];
    };
    dns = lib.mkOption {
      type = lib.types.nullOr secrets.type;
      description = "Path to agenix encrypted extra DNS records";
      default = null;
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfgNgx.enable;
        message = "Headscale requires nginx to function";
      }
      {
        assertion = cfgNgx.tls;
        message = "Headscale requires TLS to function";
      }
    ];

    age.secrets = lib.mkIf (secrets.isSecret cfg.dns) {
      ${cfg.dns.name} = {
        file = cfg.dns.path;
        owner = "headscale";
      };
    };

    services.headscale = {
      enable = true;
      port = cfg.port;
      settings = {
        server_url = "https://${name}.${cfgNgx.baseHost}";

        policy =
          let
            policy = {
              tagOwners = {
                "tag:initrd" = [ "celo@" ];
              };
              acls = [
                {
                  action = "accept";
                  src = [ "celo@" ];
                  dst = [ "tag:initrd:22" ];
                }
                {
                  action = "accept";
                  src = [ "autogroup:member" ];
                  dst = [ "*:*" ];
                }
              ];
            };
            policyFile = pkgs.writeText "headscale-policy.json" (builtins.toJSON policy);
          in
          {
            mode = "file";
            path = "${policyFile}";
          };

        dns = {
          magic_dns = true;
          override_local_dns = true;
          base_domain = "celo";
          nameservers.global = cfg.nameservers;
          extra_records_path = lib.mkIf (builtins.isPath cfg.dns) config.age.secrets.${dnsSecret}.path;
        };
      };
    };

    environment.persistence = util.given.impermanence config {
      global.directories = [
        {
          directory = "/var/lib/headscale";
          user = "headscale";
          group = "headscale";
          mode = "0700";
        }
      ];
    };
  };
}
