{ inputs, config, lib, pkgs, ...}:
{

options.my.luciole.enable = lib.mkEnableOption "Enable Luciole";

config = lib.mkIf config.my.luciole.enable
{
	services.gvfs.enable = true;

	home-manager.users.${config.my.user.username} =
	{
		imports = [ inputs.luciole.homeModules.default ];

		programs.luciole =
		{
			enable = true;
			settings =
			{
				browser =
				{
					background_opacity = 0.6;
					show_hidden = true;
					typing_mode = "typeahead";
					view_mode = "grid";
				};
			};
		};
	};
};

}