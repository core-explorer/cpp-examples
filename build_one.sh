#!/bin/sh
set -e
set -u
set -x

if [ "$(uname -o)" = "GNU/Linux" ] ; then
	LINUX=1
	CORE_PATTERN=$(cat /proc/sys/kernel/core_pattern)
	if [ "$CORE_PATTERN" = "core" ] ; then
	CORE=1
	ulimit -c unlimited
	else
	CORE=0
	fi
else
	LINUX=0
	CORE=1
	ulimit -c unlimited
fi

GDB=/usr/bin/gdb

TIMEOUT_SECS="${TIMEOUT_SECS:-60}"

if command -v timeout >/dev/null 2>&1; then
	if timeout --preserve-status 1 true >/dev/null 2>&1; then
		run_timed() {
			timeout --preserve-status "$@"
		}
	else
		run_timed() {
			timeout "$@"
		}
	fi
else
	run_timed() {
		perl -e 'alarm shift; exec @ARGV' "$@"
	}
fi

pwd
cd ./target/
for target in ./$1 ; do
	cd ./$target/
	for EXE in *Example ; do
		if [ "$EXE" = "LibraryExample" ] ; then
				export LD_AUDIT=$(pwd)/libAuditor.so
		fi
		if [ "$LINUX" = "1" ] ; then
			run_timed $TIMEOUT_SECS $GDB -batch -ex "set disable-randomization off" -ex r -ex "generate-core $EXE.gdb.core " -ex kill -ex q < /dev/null $EXE
		
		else
		    echo "settings set target.disable-aslr false" > lldb.cmd
			echo "r" >> lldb.cmd
			echo "process save-core $EXE.lldb.core" >> lldb.cmd
			echo "kill" >> lldb.cmd
			echo "q" >> lldb.cmd
			run_timed $TIMEOUT_SECS lldb --source lldb.cmd $EXE
		fi
		if [ "$CORE" = "1" ] ; then
			run_timed $TIMEOUT_SECS ./$EXE die || true
			mv core* $EXE.core || true
		fi
		if [ "$EXE" = "LibraryExample" ] ; then
				unset LD_AUDIT
		fi
	done
	cd ..
done
cd ..

