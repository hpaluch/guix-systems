#!/usr/bin/env bash
# export user's channel list
set -euo pipefail

errx () { echo "ERROR: $*" >&2; exit 1; }

cd $( dirname $0 )
td=`hostname`
# exception
[ "$td" != guix-samtb ] || td=guix-lenovo-samtb

[ -d "$td" ] || errx "Directory '$td' does not exist - do you have proper hostname?"
dst=$td/channels-`id -un`.scm
[ -f "$dst" ] || {
	mkdir -p "$(dirname $dst)"
	touch $dst
}
src=`mktemp`
trap "rm -f -- $src" EXIT
guix package --export-channels > $src

if diff --color=auto -u $dst $src; then
	echo "INFO: Channel files $dst and $src are identical - nothing to do"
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

