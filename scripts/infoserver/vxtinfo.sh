#!/bin/sh
# Start or stop the VXT 2000 InfoServer on tap0 (MiSTer Scripts menu).
# Shares vxtboot.sh's PID file: running either stops whichever server runs.
D=/media/fat/games/VXT2000
P=/tmp/vxtboot.pid
if [ -f $P ] && kill -0 "$(cat $P)" 2>/dev/null; then
	kill "$(cat $P)"
	rm -f $P
	echo "VXT server stopped"
else
	cd $D || exit 1
	mkdir -p pages
	nohup python3 infoserver.py --if tap0 --ip --kit kit --pagedir pages \
		--open-group --terminal-files \
		> /tmp/vxtboot.log 2>&1 < /dev/null &
	echo $! > $P
	echo "VXT InfoServer started; log in /tmp/vxtboot.log"
fi
