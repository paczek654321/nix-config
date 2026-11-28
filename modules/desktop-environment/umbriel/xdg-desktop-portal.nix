{ pkgs, inputs, ... }:
{

config =
{
	xdg.portal =
	{
		enable = true;
		xdgOpenUsePortal = true;
		config =
		{
			umbriel =
			{
				default =
				[
					"umbriel"
					"gtk"
				];
				"org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
			};
		};
		extraPortals = with pkgs;
		[
			inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
			xdg-desktop-portal-gtk
		];
	};
};

}