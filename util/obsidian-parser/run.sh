#! /bin/bash

_DATE=$(date '+%Y-%m-%d-%H-%S')
pushd ${HOME}/Documents/obsidian/notes/ > /dev/null
#echo $OLDPWD
ls -1 | while read -r L; do
	# logic to look for MY-ART tag
	if ! grep 'MY-ART' "$L" > /dev/null; then
		${OLDPWD}/parse.py "$L" && echo
	fi
	sleep 0.1
done | tee ${OLDPWD}/log/${_DATE}.log
popd

