{ config, lib, ...}:
let
	platform-theme = config.my.platform-theme;
	locale =  config.my.locale;
in
{

options.my.noctalia-greeter.enable = lib.mkEnableOption "Enable noctalia-greeter";

config = lib.mkIf config.my.noctalia-greeter.enable
{
	services.displayManager.noctalia-greeter =
	{
		enable = true;

		passwordlessSyncUsers = [ config.my.user.username ];

		settings =
		{
			cursor.size = 24;
			keyboard =
			{
				layout = locale.keymap;
				variant = locale.keymapVariant;
			};
		};
		
		cursorTheme =
		{
			package = platform-theme.cursor_pkg;
			name = platform-theme.cursor_name;
		};
	};
};

}