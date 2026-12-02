#!/usr/bin/env bash
# export user's manifest (list of installed packages)
set -euo pipefail

errx () { echo "ERROR: $*" >&2; exit 1; }

cd $( dirname $0 )
td=`hostname`
# exception
[ "$td" != guix-samtb ] || td=guix-lenovo-samtb

[ -d "$td" ] || errx "Directory '$td' does not exist - do you have proper hostname?"
dst=$td/package-manifest-`id -un`.scm
[ -f "$dst" ] || {
	mkdir -p "$(dirname $dst)"
	touch $dst
}
src=`mktemp`
trap "rm -f -- $src" EXIT
guix package --export-manifest > $src

if diff --color=auto -u $dst $src; then
	echo "INFO: Manifest files $dst and $src are identical - nothing to do"
else
	echo -n "Copy new config to Git [y/N]? "
	read ans
	case "$ans" in
		[yY]|[yY][eE][sS])
			cp -v $src $dst ;;
		*)	echo "WARN: copy canceled on user request" ;;
	esac
fi
exit 0

