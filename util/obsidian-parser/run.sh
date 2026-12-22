#! /bin/bash

_DATE=$(date '+%Y-%m-%d-%H-%S')
pushd ${HOME}/Documents/obsidian/notes/ > /dev/null

ls -1 | while read -r L; do
	# confirm MY-ART tag is not in use
	if ! grep 'MY-ART' "$L" > /dev/null; then
		_OUT=$(${OLDPWD}/parse.py "$L")
		if [ ! -z "$_OUT" ]; then echo "$_OUT"; fi
	fi
done | tee ${OLDPWD}/tmp/${_DATE}.log

sed '/^$/d' ${OLDPWD}/tmp/${_DATE}.log ${OLDPWD}/log/${_DATE}.log

popd

