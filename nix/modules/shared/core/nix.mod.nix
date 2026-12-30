path:
{
  lib,
  config,
  util,
  rootDir,
  secrets,
  ...
}:
let
  cfg = util.getOptions path config;
  cache = config.ragenix.decrypt secrets.rage.nix.cache;
in
{
  options = util.mkOptions path { description = "home manager"; };

  config = lib.mkIf cfg.enable {
    # Allow all packages, regardless of license
    nixpkgs.config.allowUnfree = true;

    nix = {
      # Automatic garbage collection
      gc = {
        automatic = true;
        options = "--delete-older-than 1w";
      };

      optimise = {
        automatic = true;
      };

      settings = {
        # Enable some experimental features
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        access-tokens = config.ragenix.decrypt secrets.rage.nix.accessToken;

        # Add cache
        substituters = [ "https://${cache}?priority=50" ];
        trusted-public-keys = [ "${cache}:d5f3OptR3pkL3kUU1eElQxlISPWylkCGthlOZ9qt+Mw=" ];
        fallback = true;
        connect-timeout = 60;
      };
    };
  };
}
