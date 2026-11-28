{ config, lib, ... }:
{

config = lib.mkIf config.my.luciole.enable
{	
	home-manager.users.${config.my.user.username}=
	{
		programs.noctalia.settings.theme.templates.builtin_ids = [ "luciole" ];
	};
};

}