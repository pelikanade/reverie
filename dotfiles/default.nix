let
  home = "/home/pelikanade";

  # hjem links $HOME at the paths the manifest names, so they have to exist. A
  # path from this repository is copied into a store path of its own: a path
  # inside the flake tree only exists once Nix has materialised that tree, which
  # it does lazily, and hjem then fails to activate every file with ENOENT.
  # Anything that is already in the store is left alone.
  selfContained =
    source:
    if builtins.isPath source then
      builtins.toFile (baseNameOf (toString source)) (builtins.readFile source)
    else
      source;

  # The repository owns these files, so whatever is already there is replaced.
  file = type: target: source: {
    inherit type;
    source = selfContained source;
    target = "${home}/${target}";
    clobber = true;
  };
  link = file "symlink";
  # A copy keeps the store's read-only mode unless it is given one.
  copy = target: source: file "copy" target source // { permissions = "644"; };
in
{
  version = 3;
  files = [
    (link ".bashrc.d/starship.sh" ./bash/starship.sh)
    # Zed writes its settings back from the UI, so they are copies, not links.
    (copy ".config/zed/settings.json" ./zed/settings.json)
    (copy ".config/zed/keymap.json" ./zed/keymap.json)
    (link ".config/git/config" ./git/config)
    (link ".ssh/config" ./ssh/config)
    (link ".config/gh/config.yml" ./gh/config.yml)
    (link ".config/lazygit/config.yml" ./lazygit/config.yml)
    (link ".config/atuin/config.toml" ./atuin/config.toml)
    (link ".config/nvim/init.lua" ./nvim/init.lua)
    # fcitx5's settings write these back, so they are copies.
    (copy ".config/fcitx5/config" ./fcitx5/config)
    (copy ".config/fcitx5/conf/classicui.conf" ./fcitx5/classicui.conf)
    # COSMIC's settings write the shortcuts back, so it is a copy.
    (copy ".config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom" ./cosmic/shortcuts-custom.ron)
    (link ".local/bin/fcitx5-cosmic-theme" ./fcitx5/cosmic-theme.py)
    (link ".config/systemd/user/fcitx5-cosmic-theme.service" ./fcitx5/fcitx5-cosmic-theme.service)
    (link ".config/systemd/user/fcitx5-cosmic-theme.path" ./fcitx5/fcitx5-cosmic-theme.path)
    # Enabled the way `systemctl --user enable` would: links in the target's wants.
    (link ".config/systemd/user/default.target.wants/fcitx5-cosmic-theme.service" ./fcitx5/fcitx5-cosmic-theme.service)
    (link ".config/systemd/user/default.target.wants/fcitx5-cosmic-theme.path" ./fcitx5/fcitx5-cosmic-theme.path)
  ];
}
