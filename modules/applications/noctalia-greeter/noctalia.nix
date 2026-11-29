{ config, lib, ...}:
{

config = lib.mkIf config.my.noctalia-greeter.enable
{
	home-manager.users.${config.my.user.username}=
	{
		programs.noctalia.settings.shell.greeter_sync.auto_sync = true;
	};
};

}