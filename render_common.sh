#!/bin/bash

source_root="."
processed_root="processed"
dry_run=false
force=false

setup_imagemagick() {
	if command -v magick >/dev/null 2>&1; then
		imagemagick=magick
	elif command -v convert >/dev/null 2>&1; then
		imagemagick=convert
	else
		echo "ImageMagick is required. Install it with: brew install imagemagick"
		exit 1
	fi
}

setup_colors() {
	if [ -t 1 ]; then
		green=$(tput setaf 2)
		red=$(tput setaf 1)
		yellow=$(tput setaf 3)
		reset=$(tput sgr0)
	else
		green=""
		red=""
		yellow=""
		reset=""
	fi
}

progress() {
	local current=$1
	local total=$2
	local label=$3
	local percent=100
	local display_current=$current
	local width=30
	local filled
	local empty
	local bar=""
	local spaces=""
	local i

	if [ "$total" -gt 0 ]; then
		percent=$((current * 100 / total))
	fi
	if [ "$percent" -gt 100 ]; then
		percent=100
	fi
	if [ "$current" -gt "$total" ]; then
		display_current="${total}+"
	fi
	filled=$((percent * width / 100))
	empty=$((width - filled))

	for ((i = 0; i < filled; i++)); do
		bar="${bar}#"
	done
	for ((i = 0; i < empty; i++)); do
		spaces="${spaces}-"
	done

	printf "\r\033[2K[%s%s] %3d%% (%s/%d) %s" "$bar" "$spaces" "$percent" "$display_current" "$total" "$label"
}

matches_camera() {
	local file=$1
	local camera=$2

	[[ $file == *"_${camera}.png" || $file == *"_${camera}_0000.png" ]]
}

is_product_folder() {
	local name=$1

	[[ $name == processed || $name == output || $name == v0* || $name == *_legs || $name == *_composite || $name == Comp ]] && return 1
	return 0
}

run_all_products() {
	local label=$1
	shopt -s nullglob

	for folder in ./*
	do
		[ -d "$folder" ] || continue
		f=$(basename -- "$folder")
		is_product_folder "$f" || continue

		echo "${label} $f"
		run_product "$f"
	done
}

print_write_summary() {
	local mode=$1
	local planned=$2
	local checked=$3
	local created=$4
	local overwritten=$5
	local skipped=$6
	local failed=$7

	echo "${mode}:"
	if [ "$mode" = "Dry run" ]; then
		echo "  planned: ${planned}"
		echo "  checked: ${checked}"
		echo "  would create: ${created}"
		echo "  would overwrite: ${overwritten}"
		echo "  would skip existing: ${skipped}"
		echo "  failed: ${failed}"
	else
		echo "  planned: ${planned}"
		echo "  checked: ${checked}"
		echo "  created: ${created}"
		echo "  overwritten: ${overwritten}"
		echo "  skipped existing: ${skipped}"
		echo "  failed: ${failed}"
	fi
}
