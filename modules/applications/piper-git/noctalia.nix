{ config, lib, pkgs, ...}:
let
	script = pkgs.writeShellScriptBin "set-ratbag-colors"
	''
		#!/usr/bin/env bash

		get_devices()
		{
			ratbagctl list | sed -n '/:/s/:.*//p'
		}

		get_leds()
		{
			ratbagctl "$device" profile "$profile" led get | sed -n 's/.*LED: \([0-9]\+\).*/\1/p'
		}

		process_device()
		{
			profile=$(ratbagctl "$device" profile active get)

			while read -r led; do
				set_led
			done < <(get_leds)
		}

		set_led()
		{
			ratbagctl "$device" profile "$profile" led "$led" set color "$color"
		}

		color="$1"

		while read -r device; do
			process_device
		done < <(get_devices)
	'';
	empty = pkgs.writeText "empty" "";
in
{

config = lib.mkIf config.my.piper-git.enable
{
	home-manager.users."${config.my.user.username}".programs.noctalia.settings.theme.templates.user.ratbagd =
	{
		input_path = empty;
		output_path = empty;
		pre_hook = "${script}/bin/set-ratbag-colors {{ colors.primary.default.hex_stripped | saturate 100 }}";
	};
};

}