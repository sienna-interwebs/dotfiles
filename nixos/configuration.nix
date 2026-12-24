{ config, lib, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./apple-silicon-support
    ] ++ lib.optional (builtins.pathExists ./local.nix) ./local.nix;

  hardware.asahi.enable = true;
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = false;

  networking.hostName = "nix-cunt";
  time.timeZone = "America/New_York";
  users.users.sienna = {
  	isNormalUser = true;
	extraGroups = ["wheel" "networkmanager" ];
  };

  programs.neovim.enable = true;
  programs.neovim.defaultEditor = true;
  environment.systemPackages = with pkgs; [ git
  fastfetch
  ghostty
  fuzzel
  waybar
  gcc
  swayosd
  playerctl
  mako
  pavucontrol
  pulseaudio 
  libnotify
    (writeShellScriptBin "audio-switch" ''
      headphones=$(pactl list short sinks | grep -o 'bluez_output\S*' | head -n 1)
      if [ -z "$headphones" ]; then
        notify-send "No headphones connected"
      elif [ "$(pactl get-default-sink)" = "$headphones" ]; then
        pactl set-default-sink audio_effect.j313-convolver
        notify-send "MacBook speakers"
      else
        pactl set-default-sink "$headphones"
        notify-send "Headphones"
      fi
    '')
  wl-clipboard
  swaylock
  swayidle
  swaybg
  bottom
  cava
  neo
  kitty
  spotify-player
  (python3.withPackages (ps: [ ps.pygobject3 ]))
  gtk-layer-shell
  gtk3
  gtk4-layer-shell
  grim 
  slurp
  xdotool
  wl-clip-persist
  xwayland-satellite
  adwaita-icon-theme
  vesktop
  cowsay
  xwayland-satellite
  ];

  programs.niri.enable = true;
  programs.niri.package = lib.mkIf (lib.versionOlder pkgs.libinput.version "1.33.1") (
    
    pkgs.niri.override {
      libinput = pkgs.libinput.overrideAttrs {
        version = "1.33.1";
        src = pkgs.fetchFromGitLab {
          domain = "gitlab.freedesktop.org";
          owner = "libinput";
          repo = "libinput";
          tag = "1.33.1";
          hash = "sha256-LwAxnx+/nnWavsEXnmYxHkxHukm/wvupmS5enK2ShaA=";
        };
      };
    }
  );
  programs.firefox.enable = true;
  services.greetd = { 
  	enable = true;
	useTextGreeter = true; 
	settings.default_session.command = 
		"${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
  };
  services.keyd = {
  	enable = true;
	keyboards.default.settings.meta = {
		c = "C-insert";
		v = "S-insert";
		x = "S-delete";
		z = "C-z";
		a = "C-a"; 
	};

  }; 
 
  environment.etc."libinput/local-overrides.quirks".text = ''
[Serial Keyboards]
MatchUdevType=keyboard
MatchName=keyd*keyboard
AttrKeyboardIntegration=internal

 '';

  zramSwap.enable = true;
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  networking.networkmanager.enable = true;

  system.stateVersion = "27.05";
  environment.shellAliases = {
  	atcoder = "~/tools/atcoder_recommender/atcoder";
  };
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  services.upower = {
    enable = true;
    criticalPowerAction = "PowerOff";
  };
  security.pam.services.swaylock = {}; 
  services.logind.settings.Login.HandleLidSwitch = "suspend";
  nixpkgs.config.allowUnfree = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  environment.sessionVariables.MOZ_GMP_PATH =
    "${pkgs.widevine-cdm}/gmp-widevinecdm/system-installed";

  programs.firefox.preferences = {
    "media.eme.enabled" = true;
    "media.gmp-widevinecdm.enabled" = true;
    "media.gmp-widevinecdm.visible" = true;
    "media.gmp-widevinecdm.version" = "system-installed";
    "media.gmp-widevinecdm.autoupdate" = false;
  };
}
