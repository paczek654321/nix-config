{ config, lib, pkgs, ...}:
let
	script = pkgs.writeShellScriptBin "set-brave-background"
	''
		#!/usr/bin/env bash

		cp -f "`noctalia msg wallpaper-get`" "$HOME/.config/BraveSoftware/Brave-Browser/Default/sanitized_background_images/background"
		python3 -c "
			import json, os

			path = os.path.join(
				os.environ['HOME'],
				'.config/BraveSoftware/Brave-Browser/Default/Preferences'
			)

			with open(path, 'r') as f:
				data = json.load(f)
			
			data['brave']['new_tab_page']['background']['selected_value'] = 'background'
			data['brave']['new_tab_page']['background']['type'] = 'custom_image'
			data['brave']['new_tab_page']['custom_background_image_list'] = [ 'background' ]
			
			with open(path, 'w') as f:
				json.dump(data, f)
		"
	'';
in
{

config = lib.mkIf config.my.brave.enable
{
	home-manager.users."${config.my.user.username}".programs.noctalia.settings.hooks.wallpaper_changed = "${script}/bin/set-brave-background";
};

}