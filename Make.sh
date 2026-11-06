#! /bin/bash


_compile_typst () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	typst compile -f pdf "$1" dst/pdf/typ/${_BASENAME}.pdf
}

_compile_tex () {
	_BASENAME=$(basename $(echo "$1" | cut -d '/' -f 3) .typ)
	latexmk -pdf -auxdir=tmpl/tex/build/  -output-directory=dst/pdf/tex/ "$1" 
}

_install_deps () {
	sudo pacman -Syu
	sudo pacman -S --needed - < requirements.sh.txt 
	python -m venv venv
	venv/bin/pip install -r requirements.py.txt
}

_COMM="$1"
shift
_ARGS="$1"

$_COMM "$_ARGS"

