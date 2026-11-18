SHELL := /bin/bash
.PHONY: help

D=dta
dc=documentClass
S=src
T=trg
tt=title
X=test

back-up-src:
	./Make.sh _back_up_src

compile-scad-3d:
	./Make.sh _compile_scad_3d "$(T)" "$(D)"

compile-tex:
	./Make.sh _compile_tex "$(T)"

compile-typst:
	./Make.sh _compile_typst "$(T)"

default:
	echo $(X)

git-ls:
	./Make.sh _git_ls

git-sync-ignore:
	./Make.sh _git_sync_ignore "$(T)"

help:
	@echo "COMMANDS"
	@echo "  back-up-src                                                                       Back this repo up, including ignored files"
	@echo "  compile-tex T=path/to/doc                                                         Make PDF of LaTeX markdown"
	@echo "  compile-typst T=path/to/doc                                                       Make PDF of Typst markdown"
	@echo "  git-ls                                                                            List files tracked by Git"
	@echo "  git-sync-ignore                                                                   Drop ignored files from Git cache (forget them)"
	@echo "  help                                                                              Print this menu"
	@echo "  install-deps                                                                      Install dependencies"
	@echo "  obsidian-parser                                                                   Find notes with art ideas, which are not tagged"
	@echo "  render-template S=source/template T=target/output/file D='Text data to rendered'  Interpolate text data into template"
	@echo "  make render-template-tex T=target/output/file dc=documentClass tt=title           Interpolate variable props into new TeX"
	@echo "  render-template-tex-subfile T=target/output/file D='Parent TeX document path'     Interpolate main TeX document path into subfile"
	@echo ""
	@echo "EXAMPLES"
	@echo "  make render-template S=util/tmpl/tutorial.tmpl T=util/tmpl/dst/test2.txt D='just checking'"
	@echo "  make render-template-tex T=src/tex/portfolio-2026-architecture-2.tex dc=article tt=Portfolio-2"
	@echo "  make render-template-tex-subfile T=src/tex/tutorial-template-subfile.tex D=src/tex/tutorial-subfile.tex"

install-deps:
	./Make.sh _install_deps

obsidian-parser:
	./Make.sh _obsidian_parser

render-template:
	./Make.sh _render_template "$(S)" "$(T)" "$(D)"

render-template-tex:
	./Make.sh _render_template_tex "$(T)" "$(dc)" "$(tt)"

render-template-tex-subfile:
	./Make.sh _render_template_tex_subfile "$(T)" "$(D)"

