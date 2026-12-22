path:
{
  config,
  util,
  ...
}:
let
  cfg = util.getOptions path config;
in
{
  config = util.given.enforcedHome path config cfg.enable {
    environment.persistence = util.given.impermanence config {
      global.files = [ "/etc/ragenix/key" ];
    };
  };
}
