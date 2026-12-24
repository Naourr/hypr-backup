#!/bin/bash
# cava visualizer for Waybar (12 bars)
dict='s/;//g;s/0/▁/g;s/1/▂/g;s/2/▃/g;s/3/▄/g;s/4/▅/g;s/5/▆/g;s/6/▇/g;s/7/█/g'

config_file="$(mktemp /tmp/waybar-cava.XXXXXX)"
trap 'rm -f "$config_file"; pkill -P $$ 2>/dev/null' EXIT

cat > "$config_file" << CFG
[general]
bars = 4
framerate = 20
[input]
method = pulse
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
bar_delimiter = 59
CFG

cava -p "$config_file" | sed -u "$dict"
