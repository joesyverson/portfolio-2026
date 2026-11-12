#! /bin/bash

_DATE=$(date '+%Y-%m-%d-%H-%S')

_back_up_src () {
	_BASENAME=$(basename ${PWD})
	rsync -PaAxv ${PWD}/ ../${_BASENAME}.bak/
}

_compile_typst () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	typst compile -f pdf "$1" src/typ/dst/${_BASENAME}.pdf
}

_compile_tex () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	latexmk -pdf -auxdir=src/tex/build/  -output-directory=src/tex/dst/ "$1" 
	
}

_git_ls () { git ls; }

_git_sync_ignore () {
	git rm --cached "$1"
}

_install_deps () {
	sudo pacman -Syu
	sudo pacman -S --needed - < requirements.sh.txt 
	python -m venv venv
	venv/bin/pip install -r requirements.py.txt
}


_obsidian_parser () {
	# SEARCH FOR NOTES WITH POPULATED ART SECTION BUT NOT TAGGED AS SUCH
	pushd ${HOME}/Documents/obsidian/notes/ > /dev/null
	ls -1 | while read -r L; do
		if ! grep 'MY-ART' "$L" > /dev/null; then
			${OLDPWD}/util/obsidian-parser/parse.py "$L" && echo
		fi
		sleep 0.1
	done | tee ${OLDPWD}/log/obsidian-parser_${_DATE}.log
	popd
}

_COMM="$1"
shift
_ARGS="$1"

$_COMM "$_ARGS"

