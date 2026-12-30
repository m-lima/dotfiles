path:
{
  lib,
  config,
  util,
  pkgs,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  host = config.celo.host.id;
in
{
  options = util.mkPath path {
    stateVersion = lib.mkOption {
      description = "See https://mynixos.com/nixpkgs/option/system.stateVersion";
      example = "24.11";
      type = lib.types.nonEmptyStr;
    };

    latest = lib.mkEnableOption "bleeding edge kernel" // {
      default = true;
    };

    password = lib.mkOption {
      type = secrets.type;
      description = ''
        Age encrypted hashedpassword file.
        Generate with `mkpasswd -s | agenix -e <path>`
      '';
      default = secrets.age.password.root.${host};
    };
  };

  config = lib.mkIf cfg.enable {
    # Enable all firmware, regardless of license
    hardware.enableAllFirmware = true;

    boot = {
      # Use the latest linux packages
      # Update by `nix-channel --update` or `nixos-rebuild boot --upgrade`
      kernelPackages = if cfg.latest then pkgs.linuxPackages_latest else pkgs.linuxPackages;

      # Use the systemd-boot EFI boot loader.
      loader =
        if config.celo.modules.core.disko.legacy then
          {
            grub.enable = true;
          }
        else
          {
            systemd-boot = {
              enable = true;
              configurationLimit = 10;
            };
            efi.canTouchEfiVariables = true;
          };
    };

    # Select internationalization properties.
    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS = "C.UTF-8";
        LC_MEASUREMENT = "C.UTF-8";
        LC_PAPER = "C.UTF-8";
        LC_TIME = "en_IE.UTF-8";
      };
    };

    environment.enableAllTerminfo = true;

    age.secrets = {
      ${cfg.password.name} = {
        file = cfg.password.path;
      };
    };

    users = {
      mutableUsers = false;
      users = {
        root = {
          hashedPasswordFile = config.age.secrets.${cfg.password.name}.path;
        };
      };
    };
  };
}
