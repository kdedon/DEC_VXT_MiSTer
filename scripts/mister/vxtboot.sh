#!/bin/sh
# Start or stop the VXT 2000 boot server (MiSTer Scripts menu, or
# linux/user-startup.sh to start it at every MiSTer boot).
D=/media/fat/games/VXT2000
P=/tmp/vxtboot.pid
if [ -f $P ] && kill -0 "$(cat $P)" 2>/dev/null; then
	kill "$(cat $P)"
	rm -f $P
	echo "VXT server stopped"
else
	cd $D || exit 1
	nohup python3 vxtboot.py --dir vxt --map VXTLDR=VXT021KT10.SYS \
		--map VXTLDR1=VXT021KT10.SYS > /tmp/vxtboot.log 2>&1 < /dev/null &
	echo $! > $P
	echo "VXT boot server started; log in /tmp/vxtboot.log"
fi
