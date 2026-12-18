# TODO

- [ ] Ragenix with lazy path
- [ ] Ragenix with quantum hardening (move away from ssh)
- [ ] Agenix with quantum hardening (move away from ssh)
- [ ] Ragenix with lazy path
- [ ] Caps to ESC
- [ ] Make a locale that's solid. Missing ICU configuration for en_XX
- [x] Grafana (https://grafana.com/docs/grafana/latest/setup-grafana/configure-access/configure-authentication/auth-proxy/)
- [-] Wifi keeps crashing in coal
- [x] Disable sleep in coal
- [x] cpwd/ppwd on linux (OSC 52 ??)
- [x] Zoom on Alacritty is conflicting with zoom on KDE
- [x] Snapshots for btrfs
- [x] `zsh: can't rename /home/<user>/.zsh_history.new to $HISTFILE` upon finishing a ZSH session
- [x] On finishing SSH operations
  - [x] `hostfile_replace_entries: link /home/celo/.ssh/known_hosts to /home/celo/.ssh/known_hosts.old: Invalid cross-device link`
  - [x] `update_known_hosts: hostfile_replace_entries failed for /home/celo/.ssh/known_hosts: Invalid cross-device link`
- [x] Abort configuration if `/persist/secrets/<file>` does not exist
- [x] Firefox is not persistent
- [x] Cursor for firefox
- [x] Font for terminal
- [x] Hyprland config
- [x] Impermanence
- [x] ZSH
- [x] Clean store
- [x] Optimize store
- [x] HomeManager
- [x] Unfree packages
- [x] All firmware
- [x] Latest Linux (still a thing with flakes?)
- [x] Disko with LUKS + BTRFS + (keyfile | ssh)
- [x] Limit number of NixOS boots
- [x] Password for user and for WiFi
- [x] Make user immutable (investigate if really want this)
- [x] Global stateVersion
  - [x] Specify the nixpkgs url as well
- [x] https://github.com/NixOS/nixpkgs/pull/273384/files
  - [x] /boot
  - [x] /nix
  - [x] /var/lib/nixos
  - [x] Immutable users or `passwd` `group` `shadow` `gshadow` `subuid` `subgid`
  - [x] /etc/machine-id
  - [x] /var/lib/systemd
  - [x] /var/log
    - [x] /var/log/journal
- [x] Full Disk Encryption
- [x] Diskos
- [x] Git gpg
- [x] ssh key
- [x] HomeManager modules are not compatible with a "raw" install
  - [x] ZSH is being configured with manual includes
  - [x] FZF is being configured with module options
  - [x] Bat is being configured as part of ZSH
  - [x] Git is a bit of a mess.. A little here a little there
- [x] BEMENU_OPTS not available for hyprland with UWSM

# Darwin

- [ ] Add Blank rust project
- [x] Fix the profiles (or have just a couple of them for the most basic stuff)
- [x] Currently playing on tmux
- [x] Alacritty home/end [Need to validate outside of tmux]
- [x] zsh bind key mismatch [Need to validate that it is fully covered]
- [x] Alacritty font / zoom [Using a triple bind instead]
- [x] Alacritty keys for mac
- [x] ragenix plugin is not loading

# 26.05

- [x] 26.05 Impermanence
- [x] 26.05 WiFi
- [x] 26.05 Grafo
- [x] 26.05 Nginx
- [x] 26.05 Git
- [x] 26.05 SSH
- [x] 26.05 Neovim
