{ lib, config, pkgs, ... }:
let
	cfg = config.my.NoctaliaIconTheme;

	recolor-icons = "${pkgs.recolor-icons}/bin/recolor-icons";
	icons-path = "${cfg.icon_theme_pkg}/share/icons/${cfg.icon_theme}";

	empty = pkgs.writeText "empty" "";
in
{

options.my.NoctaliaIconTheme =
{
	enable = lib.mkEnableOption "Enable NoctaliaIconTheme";
	
	icon_theme = lib.mkOption
	{
		type = lib.types.str;
		description = "Icon theme name";
    };

	icon_theme_pkg = lib.mkOption
	{
		type = lib.types.package;
		description = "Icon theme package";
    };
};

config = lib.mkIf config.my.NoctaliaIconTheme.enable
{
	home-manager.users."${config.my.user.username}".programs.noctalia.settings.theme.templates.user.NoctaliaIconTheme =
	{
		input_path = empty;
		output_path = empty;
		pre_hook =
		''
			rm -fr "$HOME/.local/share/icons/Noctalia"
			${recolor-icons} "{{ colors.primary.default.hex }}" "${icons-path}" "$HOME/.local/share/icons/Noctalia"
		'';
	};

	my.platform-theme = lib.mkDefault
	{
		icon_theme = "Noctalia";
	};	
};

}