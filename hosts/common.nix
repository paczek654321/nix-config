{ config, lib, pkgs, ... }:
{
	system.stateVersion = "25.11";
	nix.settings.experimental-features = [ "nix-command" "flakes" ];
	nixpkgs.config.allowUnfree = true;

	nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

	boot =
	{
		loader =
		{
			systemd-boot.enable = true;
			efi.canTouchEfiVariables = true;
		};
		initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" ];
	};

	fileSystems =
	{
		"/" =
		{
			device = "/dev/disk/by-label/root";
			fsType = "ext4";
		};

		"/boot" =
		{
			device = "/dev/disk/by-label/EFI";
			fsType = "vfat";
			options = [ "fmask=0077" "dmask=0077" ];
		};

		"/data" =
		{
			device = "/dev/disk/by-label/data";
			fsType = "btrfs";
		};

		"/home/${config.my.user.username}/data" =
		{
			device = "/dev/disk/by-label/data";
			fsType = "btrfs";
		};
	};

	time.timeZone = "Europe/Warsaw";

	my.locale =
	{
		defaultLocale = "en_US.UTF-8";
		dataLocale = "en_DK.UTF-8";
		keymap = "pl";
		consoleKeymap = "pl2";
	};
	
	fonts.packages = with pkgs;
	[
		nerd-fonts.symbols-only
	];

	environment.systemPackages = with pkgs;
	[
		kdePackages.gwenview
		kdePackages.kate
		kdePackages.okular
		kdePackages.isoimagewriter
		kdePackages.filelight

		anki

		grayjay
		
		vlc
		xfburn
		libreoffice

		krita
		blender
		audacity
		lmms

		obs-studio
		obsidian
		spotify
		soundux

		gamemode
		heroic

		unityhub
		dotnet-sdk
		python3

		cryptsetup
		steam-run
		appimage-run
		openssl
		jq
	];

	my.user.username = "paczek";

	my.vsftpd.enable = true;

	my.bash =
	{
		enable = true;
		prompt =
		{
			enable = true;
			plaques =
			[
				{
					command = "date +\"%H:%M\"";
					textColorCode = "\${color_on_primary}";
					bgColorCode = "\${color_primary}";
				}
				{
					command = "whoami";
					textColorCode = "\${color_on_secondary}";
					bgColorCode = "\${color_secondary}";
				}
				{
					command = "hostname";
					textColorCode = "\${color_on_primary}";
					bgColorCode = "\${color_primary}";
				}
				{
					command = ''pwd | sed "s/^\/home\/$(whoami)/~/"'';
					textColorCode = "0;0;0";
					bgColorCode = "255;255;255";
				}
				{
					condition = "git status &> /dev/null";
					command = ''echo "$(git branch --show-current)$([ -n "$(git status -s)" ] && echo '*')"'';
					textColorCode = "\${color_on_tertiary}";
					bgColorCode = "\${color_tertiary}";
				}
			];
		};
		settings.shellAliases.pass = "/data/pass.sh";
	};

	my.git =
	{
		enable = true;
		settings =
		{
			core.editor = "nano";
			init.defaultbranch = "main";
			push.autoSetupRemote = "true";
			user =
			{
				name = "paczek654321";
				email = "paczek1024@proton.me";
				signingkey = "A1EDC8D0AD0F17BF";
			};
			commit.gpgsign = true;
		};
	};

	my.vscodium =
	{
		enable = true;
		settings =
		{
			editor =
			{
				tabSize = 4;
				insertSpaces = false;
				detectIndentation = false;
				fontFamily = "Symbols Nerd Font, ${config.my.platform-theme.monospace_font}";
			};
			"[nix]".editor = config.my.vscodium.settings.editor;
		};
	};

	my.syncthing =
	{
		enable = true;
		
		devices = lib.attrsets.filterAttrs (name: value: name != config.networking.hostName)
		{
			"Pixel8".id = "3TXL52W-B7QLXDK-S7LGC4T-IDQXCIT-JNCUD2U-B52YKM2-TCTLQ3U-QLMHYAJ";
			"Loviatar".id = "SARJ757-5EDPUFQ-5X2MXL4-6HNEL3G-4T7HUAX-G4JDJOI-WMVPOKO-3BNEYQY";
			"Hephaestus".id = "UJYHBS4-VPETLAH-UMJMLG4-53TPREN-R5BVUUK-75IBTAN-KFHOZOL-7SS3RAV";
		};
		
		folders =
		{
			"Obsidian".path = "/data/other/obsidian";
		};
	};

	my.brave.enable = true;
	my.vesktop.enable = true;
	my.godot.enable = true;
	my.ssh.enable = true;
	my.fastfetch.enable = true;
	my.kde-partition-manager.enable = true;
	my.kitty.enable = true;
	my.easyeffects.enable = true;
	my.luciole.enable = true;
	my.r2modman.enable = true;
	my.piper-git.enable = true;
	my.steam.enable = true;
	my.hyprpicker.enable = true;
	my.fcitx5-mandarin.enable = true;
	

	my.platform-theme = lib.mkDefault
	{
		enableGUIToolkitTheming = true;
		font_size = 11;
		default_font = "Adwaita Sans";
		monospace_font = "Jetbrains Mono";
		default_font_pkg = pkgs.adwaita-fonts;
		monospace_font_pkg = pkgs.jetbrains-mono;
		qt_colorscheme_path = "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
		cursor_name = "breeze_cursors";
		cursor_pkg = pkgs.kdePackages.breeze;
	};

	my.NoctaliaIconTheme = lib.mkDefault
	{
		enable = true;
		icon_theme = "BeautySoline";
		icon_theme_pkg = pkgs.beauty-soline;
	};

	my.noctalia-greeter.enable = true;

	home-manager.backupFileExtension = "hm-backup";
	home-manager.overwriteBackup = true;
}