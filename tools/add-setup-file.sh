#!/bin/bash
# Put a setup file inside an image, so every card flashed from it sets itself up.
#   tools/add-setup-file.sh <image.img> <mpwrd-setup.txt>
# Changes the image in place. Needs mtools, sfdisk and jq, not root.
set -euo pipefail
[[ $# -eq 2 ]] || { sed -n '2,4s/^# //p' "$0"; exit 2; }
image=$1 setup=$2
[[ -f "$image" && -f "$setup" ]] || { echo "No such image or setup file" >&2; exit 1; }
[[ "$image" != *.xz ]] || { echo "Decompress the image first: xz -dk $image" >&2; exit 1; }

table=$(sfdisk --json "$image")
sector=$(jq '.partitiontable.sectorsize // 512' <<< "$table")
for start in $(jq '.partitiontable.partitions[].start' <<< "$table"); do
	partition="$image@@$((start * sector))"
	mdir -i "$partition" ::/mpwrd-setup.example.txt > /dev/null 2>&1 || continue
	mcopy -o -i "$partition" "$setup" ::/mpwrd-setup.txt
	echo "Added. Each card flashed from $image now sets itself up at first boot."
	exit 0
done
echo "This image has no partition for a setup file" >&2
exit 1
