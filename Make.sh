#! /bin/bash

_DATE=$(date '+%Y-%m-%d-%H-%S')

_back_up_src () {
	_BASENAME=$(basename ${PWD})
	rsync -PaAxv ${PWD}/ ../${_BASENAME}.bak/
}

_compile_typst () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	#typst compile -f pdf "$1" src/doc/dst/${_BASENAME}.pdf
	typst compile -f pdf "$1" dst/pdf/${_BASENAME}.pdf
}

_compile_tex () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	latexmk -pdf -auxdir=doc/build/  -output-directory=dst/pdf/ "$1" 
	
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
	openscad "${_S_ARGS[@]}" -o src/cad-cam/dst/${_BASENAME}.stl $_RUN_FILE

	echo "INFO: process GCODE"
	prusa-slicer --export-gcode src/cad-cam/dst/${_BASENAME}.stl --output src/cad-cam-cam/dst/${_BASENAME}.gcode
	
	echo "INFO: process PNGs"
	# Top-down view (default)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,0,0,0,0 --viewall -o src/cad-cam/dst/${_BASENAME}-top.png $_RUN_FILE
	# Front view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,0,0 --viewall -o src/cad-cam/dst/${_BASENAME}-front.png $_RUN_FILE
	# Right view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,90,0 --viewall -o src/cad-cam/dst/${_BASENAME}-right.png $_RUN_FILE
	# Left view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,270,0 --viewall -o src/cad-cam/dst/${_BASENAME}-left.png $_RUN_FILE
	# 3/4 view (common "hero" angle)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,45,0,45,0 --viewall -o src/cad-cam/dst/${_BASENAME}-triquart-45.png $_RUN_FILE
	# 3/4 view (isometric)
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,30,30,0,0 --viewall -o src/cad-cam/dst/${_BASENAME}-triquart-30.png $_RUN_FILE
	# Back view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,90,0,180,0 --viewall -o src/cad-cam/dst/${_BASENAME}-back.png $_RUN_FILE
	# Bottom view
	openscad "${_S_ARGS[@]}" --view=axes,scales --projection=ortho --camera=0,0,0,0,90,0,0 --viewall -o src/cad-cam/dst/${_BASENAME}-bottom.png $_RUN_FILE
}

_document_convert () {
	_IMG=$1
	_BASENAME=$(basename $_IMG .pdf)
	echo $_BASENAME
	magick convert -density 288 ${_IMG} src/doc/dst/${_BASENAME}.png
	#magick convert -density 288 ${_IMG} -resize 25% src/doc/dst/${_BASENAME}.png
	echo "INFO: OUTP: src/doc/dst/${_BASENAME}.png"
}

_document_git_log () {
	_OUTFILE=tmp/git-log_live.tex
	#git log --pretty=format:"\texttt{%h} & %ad & \detokenize{%s} \\\\" --date=short | sed 's/%/\\%/g' > $_OUTFILE
	git log --pretty=format:"%h & %ad & \detokenize{%s} \\\\" --date=short | sed 's/%/\\%/g' > $_OUTFILE
	echo >> $_OUTFILE
	echo "INFO: OUTP: $_OUTFILE"
}

_document_portrait_stitch () {
	_DOC="$1"
	_BASENAME=$(basename $_DOC .pdf)
	_OUTFILE="dst/pdf/${_BASENAME}_landscape.pdf"
	pdfjam --nup 2x1 --landscape  --picturecommand '\put(396,0){\line(0,1){620}}' "$_DOC" '{},1-last' -o "$_OUTFILE"
	echo "INFO: OUTP: $_OUTFILE"
}

_document_separate () {
	_DOC=$(echo "$1" | cut -d ' ' -f 1)
	_BASENAME=$(basename $_DOC .pdf)
	_BOUNDS=$(echo "$1" | cut -d ' ' -f 2)
	_FIRST=$(echo "$_BOUNDS" | cut -d ',' -f 1)
	_LAST=$(echo "$_BOUNDS" | cut -d ',' -f 2)
	pdfseparate -f $_FIRST -l $_LAST ${_DOC} src/doc/dst/${_BASENAME}_p${_FIRST}-${_LAST}.pdf
}

_git_ls () { git ls-files; }

_git_sync_ignore () {
	git rm -r --cached "$1"
}

_image_convert () {
	_IMG=$(echo "$1" | cut -d ' ' -f 1)
	_OUT_EXT=$(echo "$1" | cut -d ' ' -f 2)
	_IN_EXT=${_IMG##*.}
	_BASENAME=$(basename $_IMG .${_IN_EXT})
	magick convert ${_IMG} src/dcim/dst/${_BASENAME}.${_OUT_EXT}
	echo "INFO: OUTP: src/dcim/dst/${_BASENAME}.${_OUT_EXT}"
}


_image_process_autoproof () {
	echo "INFO: autoproof"
	_FILE_OR_DIR=$(echo "$1" | cut -d ' ' -f 1)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 2)
	_EXT=${_FILE_OR_DIR##*.}
	_BASENAME=$(basename ${_FILE_OR_DIR} .${_EXT})
	_OUTFILE=src/dcim/dst/${_BASENAME}_auto_p${_COMPRESSION}.jpg
	# autoproof | outputDirOrFile fast overwrite inputDirOrFile
	rawtherapee-cli -O $_OUTFILE -j${_COMPRESSION} -f -Y -c $_FILE_OR_DIR
	rm ${_OUTFILE}.pp3
	echo "INFO: OUTP: $_OUTFILE"
}

_image_process_profile () {
	echo "INFO: custom process"
	_FILE_OR_DIR=$(echo "$1" | cut -d ' ' -f 1)
	_PROFILE=$(echo "$1" | cut -d ' ' -f 2)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 3)
	_EXT=${_FILE_OR_DIR##*.}
	_BASENAME=$(basename ${_FILE_OR_DIR} .${_EXT})
	_OUTFILE=src/dcim/dst/${_BASENAME}_profile_p${_COMPRESSION}.jpg 
	if [ -f $_PROFILE ]; then
		# profile | outputDirOrFile profile jpgcompression overwrite inputDirOrFile
		rawtherapee-cli -O $_OUTFILE -p $_PROFILE -j${_COMPRESSION} -Y -c $_FILE_OR_DIR
		rm ${_OUTFILE}.pp3
	else echo "ERRO: a profile does not yet exist for this format. Exiting..."; exit 1; fi
	echo "INFO: OUTP: $_OUTFILE"
}

_image_process_profile_batch () {
	echo "INFO: batch custom process"
	_PATTERN=$(echo "$1" | cut -d ' ' -f 1)
	_PROFILE=$(echo "$1" | cut -d ' ' -f 2)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 3)
	for F in $(ls $_PATTERN ); do
		_image_process_profile "${F} ${_PROFILE} ${_COMPRESSION}"
	done
}

_image_process_rawproof () {
	echo "INFO: raw proof"
	_FILE_OR_DIR=$(echo "$1" | cut -d ' ' -f 1)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 2)
	_EXT=${_FILE_OR_DIR##*.}
	_BASENAME=$(basename ${_FILE_OR_DIR} .${_EXT})
	_PROFILE=src/dcim/cnf/rawproof-${_EXT}.pp3
	_OUTFILE=src/dcim/dst/${_BASENAME}_raw_p${_COMPRESSION}.jpg 
	if [ -f $_PROFILE ]; then
		# rawproof | outputDirOrFile profile jpgcompression overwrite inputDirOrFile
		rawtherapee-cli -O $_OUTFILE -p $_PROFILE -j${_COMPRESSION} -Y -c $_FILE_OR_DIR
		rm ${_OUTFILE}.pp3
	else echo "ERRO: a profile does not yet exist for this format. Exiting..."; exit 1; fi
	echo "INFO: OUTP: $_OUTFILE"
}

_image_process_sidecar () {
	echo "INFO: sidecar process"
	_FILE_OR_DIR=$(echo "$1" | cut -d ' ' -f 1)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 2)
	_EXT=${_FILE_OR_DIR##*.}
	_BASENAME=$(basename ${_FILE_OR_DIR} .${_EXT})
	_OUTFILE=src/dcim/dst/${_BASENAME}_sidecar_p${_COMPRESSION}.jpg 
	if [ -f ${_FILE_OR_DIR}.pp3 ]; then
		# sidecar profile | outputDirOrFile useSidecarIfPres jpgcompression overwrite inputDirOrFile
		rawtherapee-cli -O $_OUTFILE -j${_COMPRESSION} -s -Y -c $_FILE_OR_DIR
		rm ${_OUTFILE}.pp3
	else echo "ERRO: you must create a sidecar. Open the raw in Rawtherapee to do so."; fi
	echo "INFO: OUTP: $_OUTFILE"
}

_image_process_suite () {
	_FILE_OR_DIR=$(echo "$1" | cut -d ' ' -f 1)
	_CUSTOM_PROFILE=$(echo "$1" | cut -d ' ' -f 2)
	_COMPRESSION=$(echo "$1" | cut -d ' ' -f 3)
	_image_process_autoproof "${_FILE_OR_DIR} ${_COMPRESSION}" 
	_image_process_profile "${_FILE_OR_DIR} ${_CUSTOM_PROFILE} ${_COMPRESSION}" 
	_image_process_rawproof "${_FILE_OR_DIR} ${_COMPRESSION}" 
	_image_process_sidecar "${_FILE_OR_DIR} ${_COMPRESSION}" 
}

_image_shrink () {
	_IMG=$(echo "$1" | cut -d ' ' -f 1)
	_SHRINKAGE=$(echo "$1" | cut -d ' ' -f 2)
	_EXT=${_IMG##*.}
	if echo $_EXT | grep -Ei 'jpg|jpeg' > /dev/null; then
		_BASENAME=$(basename $_IMG .${_EXT})
		magick convert -resize ${_SHRINKAGE}% ${_IMG} src/dcim/dst/${_BASENAME}_p${_SHRINKAGE}.jpg
		echo "INFO: OUTP: src/dcim/dst/${_BASENAME}_p${_SHRINKAGE}.jpg"
	else echo "ERRO: image must be converted to JPG/JPEG before shrinkage."; return 1; fi
	
}

_install_deps () {
	sudo pacman -Syu
	sudo pacman -S --needed - < requirements.sh.txt 
	echo "INFO: authorize privileges for access to saned and scanner groups."
	sudo usermod -a -G saned $USER; sudo usermod -a -G scanner $USER
	python -m venv venv
	venv/bin/pip install -r requirements.py.txt
	echo "INFO: log out, then in, to join scanner groups"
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

_peripheral_scan () {
	_OUT_FILE=$1
	scanimage --format=tiff -o src/dcim/$_OUT_FILE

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

_stats () {
	_FILES_ROOT=$(find . -maxdepth 1 -type f | wc -l)
	#_FILES_UTIL_OBSIDIAN_PARSER=$(find . -maxdepth 1 -type f | wc -l)
	echo "INFO: ROOT FILES: $_FILES_ROOT"
}

_qr_from_url () {
	_URL="$1"
	_SANSAN="$( echo $1 | sed 's+https://++g; s+http://++g; s/www\.//g; s|[/?:@&=+#%]|-|g; s/^-+//g; s/-$//g' | tr '.' '-')"
	_OUTFILE="src/blob/dst/${_SANSAN}.png"
	printf "$_URL\n" > src/blob/${_SANSAN}.txt
	qrencode -o $_OUTFILE $1
	echo "INFO: OUTP: src/blob/dst/${_SANSAN}.png"
}

_qr_from_email () {
	_URL="$1"
	_SANSAN="$( echo $1 | sed 's+mailto:++g; s|[/?:@&=+#%]|-|g; s/^-+//g; s/-$//g' | tr '.' '-')"
	_OUTFILE="src/blob/dst/${_SANSAN}.png"
	printf "$_URL\n" > src/blob/${_SANSAN}.txt
	qrencode -o $_OUTFILE $1
	echo "INFO: OUTP: src/blob/dst/${_SANSAN}.png"
}

_qr_from_tele () {
	_URL="$1"
	_SANSAN="$( echo $1 | sed 's/tel://g; s|[/?:@&=+#%]|-|g; s/^-+//g; s/-$//g; s/--/-/g; s/^-//g' | tr '.' '-')"
	_OUTFILE="src/blob/dst/${_SANSAN}.png"
	printf "$_URL\n" > src/blob/${_SANSAN}.txt
	qrencode -o $_OUTFILE $1
	echo "INFO: OUTP: src/blob/dst/${_SANSAN}.png"
}

_COMM="$1"
shift
_ARGS="$@"

#echo "$_COMM $_ARGS"
$_COMM "$_ARGS"

