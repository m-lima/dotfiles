path:
{
  lib,
  config,
  util,
  pkgs,
  ...
}:
let
  cfg = util.getOptions path config;
  absPathStr = lib.types.strMatching "^/[^\n]+$";
  decrypt =
    secret:
    pkgs.runCommand "ragenix-decrypt"
      {
        nativeBuildInputs = [ pkgs.rage ];
        inherit (cfg) cacheEpoch;
      }
      ''
        mkdir -p "$out"
        err_file="$TMPDIR/rage.err"
        dec_file="$TMPDIR/decrypted.nix"

        function emit_error {
          printf 'ragenix failed decrypting `%s`\n%s' '${builtins.baseNameOf (toString secret)}' "$1" > "$out/error.txt"
          cat << 'EOF' > "$out/default.nix"
        { err = builtins.readFile ./error.txt; }
        EOF
        }

        if [ ! -e "${cfg.key}" ]; then
          emit_error 'ragenix key not readable for the sandbox at `${cfg.key}`
        Make sure the file exists, that it belongs to `root:nixbld` with `0440` mode
        And ensure that it is allowed in `config.nix.settings.extra-sandbox-paths = [ "${cfg.key}?" ]` or `NIX_CONFIG="extra-sandbox-paths = ${cfg.key}?"`'
          exit
        fi

        if [ ! -r "${cfg.key}" ]; then
          emit_error 'ragenix key not readable for the sandbox at `${cfg.key}`
        Make sure the file exists, that it belongs to `root:nixbld` with `0440` mode
        And ensure that it is allowed in `config.nix.settings.extra-sandbox-paths = [ "${cfg.key}?" ]` or `NIX_CONFIG="extra-sandbox-paths = ${cfg.key}?"`'
          exit
        fi

        if rage --decrypt --identity "${cfg.key}" "${secret}" > "$dec_file" 2> "$err_file"; then
          {
            printf '{ ok = ('
            cat "$dec_file"
            printf '); }'
          } > "$out/default.nix"
        else
          emit_error "$(cat "$err_file")"
        fi
      '';
in
{
  options = util.mkOptions path {
    decrypt = lib.mkOption {
      type = lib.types.functionTo lib.types.attrs;
      readOnly = true;
      internal = true;
      default = decrypt;
    };

    key = lib.mkOption {
      type = absPathStr;
      description = "Path to a private key to use as identity for decryption";
      default = "${config.celo.modules.core.disko.mounts.persist.mountpoint}/etc/ragenix/key";
    };

    cacheEpoch = lib.mkOption {
      type = lib.types.int;
      default = 0;
      description = ''
        Bump this integer if a bootstrap build ran before the age key existed
        and cached an `{ error = ...; }` derivation in /nix/store.
      '';
    };
  };

  config = {
    nix.settings.extra-sandbox-paths = [ "${cfg.key}?" ];
  };
}
