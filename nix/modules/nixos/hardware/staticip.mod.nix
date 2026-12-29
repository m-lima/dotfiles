path:
{
  lib,
  config,
  pkgs,
  util,
  ...
}:
let
  cfg = util.getOptions path config;
  secretsFile = config.age.secrets.${config.celo.modules.hardware.wifi.secretsFile.name}.path;
  wpaConf = pkgs.runCommand "wpa_initrd.conf" { } ''
    sed '/ctrl_interface_group=/d' ${config.environment.etc."wpa_supplicant/nixos.conf".source} > $out
  '';
in
{
  options = util.mkOptions path {
    interface = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "Name of the interface to set static IP to";
    };
    ip = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "Static value to use as IP";
    };
    nameservers = lib.mkOption {
      type = lib.types.nonEmptyListOf lib.types.singleLineStr;
      description = "IP of the DNS resolver";
      default = [ cfg.gateway ];
    };
    gateway = lib.mkOption {
      type = lib.types.singleLineStr;
      description = "Gateway for the network";
    };
    wakeOnLan = lib.mkEnableOption "wake-on-lan";
    boot = {
      enable = lib.mkEnableOption "initrd networking";
      initrdModules = lib.mkOption {
        type = lib.types.listOf lib.types.singleLineStr;
        description = "Modules to load for initrd static IP";
        default = [ ];
      };
      wifi = lib.mkEnableOption "WiFi on boot";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.boot.wifi -> config.celo.modules.hardware.wifi.enable;
        message = "Trying to enable boot-time WiFi without enabling WiFi";
      }
    ];

    networking = {
      interfaces.${cfg.interface} = {
        wakeOnLan = lib.mkIf cfg.wakeOnLan {
          enable = true;
        };

        ipv4.addresses = [
          {
            address = cfg.ip;
            prefixLength = 24;
          }
        ];
        useDHCP = false;
      };
      defaultGateway = cfg.gateway;
      nameservers = cfg.nameservers;
    };

    boot = lib.mkIf cfg.boot.enable {
      initrd = lib.mkMerge [
        {
          availableKernelModules = cfg.boot.initrdModules;
          systemd.network = {
            enable = true;
            networks."10-static" = {
              matchConfig.Name = cfg.interface;
              address = [ "${cfg.ip}/24" ];
              gateway = [ cfg.gateway ];
              dns = [ cfg.gateway ];
            };
          };
        }
        (lib.mkIf cfg.boot.wifi {
          secrets = {
            "/etc/wpa_supplicant/wpa_supplicant-${cfg.interface}.conf" = "${wpaConf}";
            ${secretsFile} = secretsFile;
          };

          systemd = {
            packages = [ pkgs.wpa_supplicant ];
            initrdBin = [ pkgs.wpa_supplicant ];
            targets.initrd.wants = [ "wpa_supplicant@${cfg.interface}.service" ];

            services."wpa_supplicant@" = {
              unitConfig.DefaultDependencies = false;
              after = [ "initrd-nixos-copy-secrets.service" ];
              wants = [ "initrd-nixos-copy-secrets.service" ];
              before = [ "network.target" ];
              serviceConfig.RuntimeDirectory = "wpa_supplicant/control";
            };
          };
        })
      ];
    };
  };
}
