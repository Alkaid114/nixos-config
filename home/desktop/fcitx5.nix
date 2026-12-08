{ pkgs, ... }:
let
  rime-wanxiang-zrm = pkgs.fetchzip {
    url = "https://github.com/amzxyz/rime-wanxiang/releases/download/v18.2.3/rime-wanxiang-zrm-fuzhu.zip";
    sha256 = "sha256-y5Op7hi3WjXNKO86nXgguwr8Hv43eGvAQEI+jmHF+Uw=";
    stripRoot = false;
  };
in
{
  home.file.".local/share/fcitx5/rime" = {
    source = rime-wanxiang-zrm;
    recursive = true;
  };

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5 = {
      waylandFrontend = true;
      addons =
        with pkgs;
        [
          fcitx5-mozc
          fcitx5-gtk
          qt6Packages.fcitx5-chinese-addons
          fcitx5-nord
          fcitx5-rime
          fcitx5-table-extra
        ]
        ++ (with kdePackages; [
          fcitx5-qt
          fcitx5-configtool
        ]);
      settings = {
        globalOptions = {
          "Appearance" = {
            "DarkTheme" = "Nord-Dark";
            "Theme" = "Nord-Dark";
          };
          "Hotkey/TriggerKeys" = {
            "0" = "Alt+Shift+Alt_L";
          };
        };
        addons = {
          "classicui"."globalSection" = {
            "Font" = "Noto Sans CJK SC 11";
            "MenuFont" = "Noto Sans CJK SC 11";
            "Theme" = "Nord-Light";
            "DarkTheme" = "Nord-Dark";
            "UseDarkTheme" = true;
            "PerScreenDPI" = true;
            "UseAccentColor" = true;
            "EnableFractionalScale" = true;
          };
          "clipboard"."globalSection" = {
            "TriggerKey" = "";
          };
          "rime"."globalSection" = {
            "SwitchInputMethodBehavior" = "Commit raw input";
          };
        };
        inputMethod = {
          "Groups/0" = {
            "Name" = "Default";
            "Default Layout" = "us";
            "DefaultIM" = "keyboard-us";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "rime";
          GroupOrder."0" = "Default";
        };
      };
    };
  };

  home.sessionVariables = {
    XMODIFIERS = "@im=fcitx";
    QT_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };

  systemd.user.sessionVariables = {
    XMODIFIERS = "@im=fcitx";
    QT_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };
}
