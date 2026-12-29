{ pkgs, ... }: {
  home.packages = with pkgs; [
    vim-full
    curl
    wget
    xclip
    git
    lazygit
    gh
    kitty
    picom
    feh
    unclutter-xfixes
    dmenu
    fzf
    jq
    i3-auto-layout
    typst
    typstyle

    # utilities
    flameshot
    gimp
    btop
    bunnyfetch
    mpv
    smartmontools
    multimarkdown
    entr
    tor-browser
    qbittorrent
    poppler-utils
    qemu
    wireshark
    weechat
    autotiling
    ispell
    (aspellWithDicts (
      dicts: with dicts; [
        en
        en-computers
        en-science
      ]
    ))
    nixd
    nixfmt
    usbutils
    isync
    mu
    b4

    # Unfree trash
    discord
    spotify
    google-chrome
    zoom
  ];
}
