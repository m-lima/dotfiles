path:
{
  lib,
  config,
  util,
  ...
}:
let
  cfg = util.getOptions path config;
  xdg = util.xdg config;
in
{
  options = util.mkOptions path {
    multiAccount = lib.mkEnableOption "multi-account containers" // {
      default = true;
    };
    keepass = lib.mkEnableOption "keepass integration" // {
      default = config.celo.modules.programs.ui.keepass.enable;
    };
    vim = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "vimium"
          "vimium-c"
          "tridactyl"
        ]
      );
      description = "Vim-style interface";
      default = "vimium";
    };
  };

  config = util.given.enforcedHome path config cfg.enable {
    home-manager = {
      programs = {
        firefox = {
          enable = true;

          policies =
            let
              lock = value: {
                Value = value;
                Status = "locked";
              };
            in
            {
              AppAutoUpdate = false;
              DisableTelemetry = true;
              DisableFirefoxStudies = true;
              DontCheckDefaultBrowser = true;
              DisablePocket = true;
              TranslateEnabled = false;

              Preferences = {
                "extensions.pocket.enabled" = lock false;
                "browser.newtabpage.pinned" = lock "";
                "browser.topsites.contile.enabled" = lock false;
                "browser.newtabpage.activity-stream.showSponsored" = lock false;
                "browser.newtabpage.activity-stream.system.showSponsored" = lock false;
                "browser.newtabpage.activity-stream.showSponsoredTopSites" = lock false;

                "browser.tabs.warnOnClose" = lock true;
              };

              ExtensionSettings = {
                "*" = {
                  installation_mode = "blocked";
                };
                "uBlock0@raymondhill.net" = {
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
                  installation_mode = "force_installed";
                };
              }
              // (lib.optionalAttrs cfg.multiAccount {
                "@testpilot-containers" = {
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
                  installation_mode = "force_installed";
                };
              })
              // (lib.optionalAttrs cfg.keepass {
                "keepassxc-browser@keepassxc.org" = {
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
                  installation_mode = "force_installed";
                };
              })
              // (
                if cfg.vim == "vimium" then
                  {
                    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
                      install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
                      installation_mode = "force_installed";
                    };
                  }
                else if cfg.vim == "vimium-c" then
                  {
                    "vimium-c@gdh1995.cn" = {
                      install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-c/latest.xpi";
                      installation_mode = "force_installed";
                    };
                  }
                else if cfg.vim == "tridactyl" then
                  {
                    "tridactyl.vim@cmcaine.co.uk" = {
                      install_url = "https://addons.mozilla.org/firefox/downloads/latest/tridactyl-vim/latest.xpi";
                      installation_mode = "force_installed";
                    };
                  }
                else
                  { }
              );

              SearchEngines = {
                Add = [
                  {
                    Name = "Startpage";
                    URLTemplate = "https://www.startpage.com/do/dsearch?prfe=baa13e74d1af35e52f6ab557264626250d4a32cc9650578c6de926fc68bca6ba896285c6056e0c2849c0f10b1c9874c7ba3e7e4b77659be952d99414bd3fd306b46742078bcc52a6943d3d5f&q={searchTerms}";
                  }
                  {
                    Name = "StartpagePost";
                    URLTemplate = "https://www.startpage.com/sp/search";
                    Method = "POST";
                    PostData = "prfe=baa13e74d1af35e52f6ab557264626250d4a32cc9650578c6de926fc68bca6ba896285c6056e0c2849c0f10b1c9874c7ba3e7e4b77659be952d99414bd3fd306b46742078bcc52a6943d3d5f&query={searchTerms}";
                  }
                ];
                Default = "StartpagePost";
              };
            };

          profiles = {
            default = {
              id = 0;
              name = "default";
              isDefault = true;

              settings = {
                "browser.compactmode.show" = true;
              };
            };
          };
        };
      };

      home.file = lib.mkIf (cfg.vim == "vimium") {
        "${xdg.rel "configHome"}/vimium/vimium-options.json".text = builtins.toJSON {
          settingsVersion = "2.4.2";
          keyMappings = "map ; passNextKey";
        };
      };
    };
  };
}
