#! /bin/bash

scriptpath="$(readlink -f "$0")"
srcdir="$(dirname "$scriptpath")"
dstdir="rom-maps"

convert_files () {
	IFS=$'\n'
	for thefile in $( find "$srcdir" -type f -path '*/from*' \( -name '*.lst' -o -name '*.map' \) ); do
		name="$(basename "$thefile")"
		echo "doing $name ..."
		tr '\r' '\n' < "$thefile" | perl -ne '
			if (/^([^\s]*?)(?:[ \t]+(?:ROM\w+|Main))?[ \t]+\$?[0-9A-F]+,\$?([0-9A-F]+)(?:[ \t]+[#ER]*)?$/) {
				printf("%08X %s\n", hex($2), $1);
			} elsif (/ size (?:ROM\w+|Main) \$?([0-9A-F]+)$/) {
				printf("%08X size_Main\n", hex($1));
			} else {
				printf STDERR ("unknown: %s", $_);
			}
		' | sort | perl -pe 's/0*(\w+) (.*)/$2 0x$1 l/' > "$dstdir/${name/.map/.lst}.txt"
	done
	for thefile in $(find "$srcdir" -type f -name 'RomInfo'); do
		name="$(basename "$thefile")"
		echo "doing $name ..."
		tr '\r' '\n' < "$thefile" | perl -ne '
			if (/^([^\s].*?)[ \t]+\$(\w+)\s*$/) {
				printf("%08X %s\n", hex($2) & 0x3FFFFF, $1);
			} else {
				printf STDERR ("unknown: %s", $_);
			}
		' | sort | perl -pe 's/0*(\w+) (.*)/$2 0x$1 l/' > "$dstdir/${name/.txt/}.txt"
	done
}

convert_files 2> /tmp/errors.txt
sort -u /tmp/errors.txt
