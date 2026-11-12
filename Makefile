SHELL := /bin/bash
.PHONY: help

X=test
T=

back-up-src:
	./Make.sh _back_up_src

compile-typst:
	./Make.sh _compile_typst "$(T)"

compile-tex:
	./Make.sh _compile_tex "$(T)"

default:
	echo $(X)

git-ls:
	./Make.sh _git_ls

git-ls:
	./Make.sh _git_sync_ignore "$(T)"

help:
	@echo "Commands"
	@echo "  compile-typst T=path/to/doc Make PDF of Typst markdown"
	@echo "  help                        Print this menu"
	@echo "  install-deps                Install dependencies"
	@echo "  obsidian-parser             Find notes with art ideas, which are not tagged"

install-deps:
	./Make.sh _install_deps

obsidian-parser:
	./Make.sh _obsidian_parser

