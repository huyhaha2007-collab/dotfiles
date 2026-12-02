-- Written by install.sh from what localectl reported on this machine.
-- hyprland.lua loads it after its own input block, so this wins. It is
-- not rewritten: edit it at will (kb_layout takes a list, e.g. "us,es").
hl.config({ input = { kb_layout = "us", kb_variant = "" } })
