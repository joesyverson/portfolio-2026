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


_compile_scad_2d () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .scad)
	echo "INFO: process DXF"
	openscad -o src/cad/dst/${_BASENAME}.dxf $1
	echo "INFO: process SVG"
	openscad -o src/cad/dst/${_BASENAME}.svg $1
	echo "INFO: process PNGs"
	openscad --viewall --autocenter -o src/cad/dst/${_BASENAME}.png $1
}

_compile_scad_3d () {
	_RUN_FILE=$(echo "$1" | cut -d ' ' -f 1)
	_BASENAME=$(basename $(echo "$_RUN_FILE" | cut -d '/' -f 3) .scad)
	_PARAM_FILE=$(echo "$1" | cut -d ' ' -f 2)

	_S_ARGS=()
	if [ ! -z $_PARAM_FILE ] && [ -f $_PARAM_FILE ]; then
		while IFS='=' read -r key value; do
			[[ "$key" =~ ^# ]] && continue
			_S_ARGS+=("-D" "${key}=${value}")
		done < $_PARAM_FILE
	fi

	echo "INFO: SCAD ARGS: ${_S_ARGS[@]}" 

	echo "INFO: process STL"
	openscad "${_S_ARGS[@]}" -o src/cad/dst/${_BASENAME}.stl $_RUN_FILE
	
	echo "INFO: process PNGs"
	# Top-down view (default)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,0,0,0,0 --viewall -o src/cad/dst/${_BASENAME}-top.png $_RUN_FILE
	# Front view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,0,0 --viewall -o src/cad/dst/${_BASENAME}-front.png $_RUN_FILE
	# Right view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,90,0 --viewall -o src/cad/dst/${_BASENAME}-right.png $_RUN_FILE
	# Left view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,270,0 --viewall -o src/cad/dst/${_BASENAME}-left.png $_RUN_FILE
	# 3/4 view (common "hero" angle)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,45,0,45,0 --viewall -o src/cad/dst/${_BASENAME}-triquart-45.png $_RUN_FILE
	# 3/4 view (isometric)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,30,30,0,0 --viewall -o src/cad/dst/${_BASENAME}-triquart-30.png $_RUN_FILE
	# Back view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,180,0 --viewall -o src/cad/dst/${_BASENAME}-back.png $_RUN_FILE
	# Bottom view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,0,90,0,0 --viewall -o src/cad/dst/${_BASENAME}-bottom.png $_RUN_FILE
}

_git_ls () { git ls-files; }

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

_render_template () {
	_TMPL=$(echo "$@" | cut -d ' ' -f 1)	
	_RENDER=$(echo "$@" | cut -d ' ' -f 2)
	_DATA=$(echo "$@" | cut -d ' ' -f 3-)
	echo "DEBG: ./util/tmpl/templater.py  -t $_TMPL -r $_RENDER -d $_DATA"
	./util/tmpl/templater.py  -t "$_TMPL" -r "$_RENDER" -d "$_DATA"
}

_render_template_tex () {
	_RENDER=$(echo "$@" | cut -d ' ' -f 1)
	_DOCUMENT_CLASS=$(echo "$@" | cut -d ' ' -f 2)
	_TITLE=$(echo "$@" | cut -d ' ' -f 3)
	_TMPL="util/tmpl/la.tex.j2"

	if [ -f "$_RENDER" ]; then echo "ERRO: file $_RENDER already exists. Remove the file instead of overwriting it. Exiting..."; exit 1; fi
	_render_template "$_TMPL $_RENDER {\"document_class\":\"$_DOCUMENT_CLASS\",\"title\":\"$_TITLE\"}"
}

_render_template_tex_subfile () {
	_RENDER=$(echo "$@" | cut -d ' ' -f 1)
	_DATA=$(echo "$@" | cut -d ' ' -f 2-)
	_TMPL="util/tmpl/subfile.tex.j2"
	
	if [ -f "$_RENDER" ]; then echo "ERRO: file $_RENDER already exists. Remove the file instead of overwriting it. Exiting..."; exit 1; fi
	_render_template "$_TMPL $_RENDER $_DATA"
}



_COMM="$1"
shift
_ARGS="$@"

echo "$_COMM $_ARGS"
$_COMM "$_ARGS"

