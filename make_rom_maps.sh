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
	for thefile in $(find "$srcdir" -type f -path '*/from*' -iname '*rominfo*'); do
		name="$(basename "$thefile")"
		echo "doing $name ..."
		tr '\r' '\n' < "$thefile" | iconv -f MACROMAN -t UTF8 | perl -ne '
			if (0) {
			} elsif (/^[^:]+:\s+\$\w+ bytes$/) {
			
			#} elsif (/^(?:...... [-\d]+ Link Map:(?: \(Native PowerPC Code\))?|Resource Count = \d+|Resources Start at:\s+\$\w+|(?:Code|DeclData|Free|Resources|Total Size):\s+\$\w+(?: bytes)?\s+\d+ k|Built on .*|[-\s]+)$/) {
			} elsif (/^'"'"'(....)'"'"'\s+([-\d]+)\s+\$([0-9A-Fa-f]+)\s+\$[0-9A-Fa-f]+\s+(?:.*:)?([^:]+?)(?:\.(?:ROM\.RSRC|RSRC|rsrc))?$/) {
				printf("%08X %s_%d_%s\n", hex($3) & 0x3FFFFF, $1, $2, $4);
			} elsif (/^\('"'"'(....)'"'"',ID=([-\d]+)\)\s+\$([0-9A-Fa-f]+)\s+\d+\s+\“(?:.*:)?([^:]+?)(?:\.(?:ROM\.RSRC|RSRC|rsrc))?\”$/) {
				printf("%08X %s_%d_%s\n", hex($3) & 0x3FFFFF, $1, $2, $4);
			} elsif (/^(DeclData|Resources?) (?:loaded at|location|Start at):\s+\$([0-9A-Fa-f]+)$/) {
				printf("%08X %s\n", hex($2) & 0x3FFFFF, $1);
			} elsif (/^DeclData [sS]ize:\s+\$([0-9A-Fa-f]+)$/) {
				#
			} elsif (/^\s*(.+?)(?:\s+\$[0-9A-Fa-f]+,\$[0-9A-Fa-f]+)?\s+\$([0-9A-Fa-f]+)(?:\s+size=\$[0-9A-Fa-f]+)?(?:\s+(?:local .*|extern .*|\(File .*; Line •!\d+:\/∂n\/\)|(?:\[\w\] )?[^\s\$]*))?\s*$/) {
				printf("%08X %s\n", hex($2) & 0x3FFFFF, $1);
			} elsif (/^\s*\(Branch at \$(\w+) to \$(\w+)(?:\s+size=\$\w+)?\)$/) {
				printf("%08X Branch_to_\$%X\n", hex($1), hex($2));
			} else {
				printf STDERR ("unknown: %s", $_);
			}
		' | sort | perl -0777 -pe '
			while (/^(?{$X=pos()})(\w+) __m__(.+)\n(?{$Y=pos()})/mg) {
				$val = $1;
				$nam = quotemeta($2);
				if (/^$val (?:__v__)?$nam$/m) {
					substr($_, $X, $Y-$X) = "";
					pos() = $X;
				}
			}
		' | perl -pe 's/0*(\w+) (.*)/$2 0x$1 l/' > "$dstdir/${name/.txt/}.txt"
	done
}

convert_files 2> /tmp/errors.txt
sort -u /tmp/errors.txt
