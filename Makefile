SHELL := /bin/bash
.PHONY: help

C=cnf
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

document-git-log:
	./Make.sh _document_git_log

document-convert:
	./Make.sh _document_convert $(T)

document-portrait-stitch:
	./Make.sh _document_portrait_stitch $(T)

document-separate:
	./Make.sh _document_separate $(T) $(D)


git-ls:
	./Make.sh _git_ls

git-sync-ignore:
	./Make.sh _git_sync_ignore "$(T)"

help:
	@echo " COMMANDS"
	@echo "   back-up-src                                                                       Back this repo up, including ignored files"
	@echo "   compile-tex T=path/to/doc                                                         Make PDF of LaTeX markdown"
	@echo "   compile-scad-3d T=path/to/scad D=path/to/cnf                                      Make STL, GCode, PNG views of SCAD"
	@echo "   compile-typst T=path/to/doc                                                       Make PDF of Typst markdown"
	@echo "   document-convert T=path/to/doc                                                    Convert PDF to PNG"
	@echo "   document-separate T=path/to/doc D=firstPage,lastPage                              Extract pages from PDF to sub-PDF"
	@echo "   git-ls                                                                            List files tracked by Git"
	@echo "   git-sync-ignore                                                                   Drop ignored files from Git cache (forget them)"
	@echo "   help                                                                              Print this menu"
	@echo "   image-convert T=path/to/target D=endFileFormat                                    Convert image format"
	@echo "   image-process-autoproof T=path/to/target D=compressionPercent                     Output balance proof for raw image"
	@echo "   image-process-profile T=path/to/target C=path/to/profile D=compressionPercent     Output JPG from raw image using profile"
	@echo "   image-process-profile-batch T=\"'/path/to/target/BASHglob'\"                        Process profile for a batch of images using BASH glob"
	@echo "                               C=path/to/profile  D=compressionPercent"
	@echo "   image-process-rawproof T=path/to/target D=compressionPercent                      Output processed JPG copy of raw image"
	@echo "   image-process-sidecar T=path/to/target D=compressionPercent                       Output JPG from raw image using sidecar profile"
	@echo "   image-process-suite T=path/to/target C=path/to/profile D=compressionPercent       Process autoproof, raw proof, profile and side car from raw image"
	@echo "   image-shrink T=path/to/target D=endPercentage                                     Shrink an image to percentage of original size"
	@echo "   install-deps                                                                      Install dependencies"
	@echo "   obsidian-parser                                                                   Find notes with art ideas, which are not tagged"
	@echo "   render-template S=source/template T=target/output/file D='Text data to render'    Interpolate text data into template"
	@echo "   render-template-tex T=target/output/file dc=documentClass tt=title                Interpolate variable props into new TeX"
	@echo "   render-template-tex-subfile T=target/output/file D='Parent TeX document path'     Interpolate main TeX document path into subfile"
	@echo "   qr-from-email T=mailto:email                                                      Create QR PNG from email address"
	@echo "   qr-from-url T=tel:+NNNNNNNN                                                       Create QR PNG from tele no"
	@echo "   qr-from-url T=https://domain                                                      Create QR PNG URL"
	@echo "   stats                                                                             Numbers tracking the size of this thing (WIP)"
	@echo ""
	@echo " EXAMPLES"
	@echo "   make compile-scad-3d T=src/cad/exp-01-staircase.scad D=src/cad/cnf/exp-01-staircase.cnf"
	@echo "   make document-convert T=src/doc/dst/portfolio-2026-architecture_model-pipeline_p2-2.pdf"
	@echo "   make document-separate T=src/doc/dst/portfolio-2026-architecture_model-pipeline.pdf D=2,2"
	@echo "   make image-convert T=src/dcim/buttressed-sketchbooks-and-fragments_iphone_1.jpg D=png"
	@echo "   make image-process-autoproof T=src/dcim/IMG_1346.CR3 D=50"
	@echo "   make image-process-profile T=src/dcim/IMG_1346.CR3 C=src/dcim/cnf/rawproof-CR3.pp3 D=50"
	@echo "   make image-process-profile-batch T=\"'src/dcim/IMG_02*.CR3'\" C=src/dcim/cnf/testBatch-IMG_0268.CR3.pp3 D=50"
	@echo "   make image-process-rawproof T=src/dcim/IMG_1346.CR3 D=50"
	@echo "   make image-process-sidecar T=src/dcim/IMG_1346.CR3 D=50"
	@echo "   make image-process-suite T=src/dcim/test-IMG_1346.CR3 C=src/dcim/cnf/test-IMG_1346.CR3.pp3 D=50"
	@echo "   make image-shrink T=src/dcim/buttressed-sketchbooks-and-fragments_iphone_1.jpg D=50"
	@echo "   make render-template S=util/tmpl/tutorial.tmpl T=util/tmpl/dst/test2.txt D='just checking'"
	@echo "   make render-template-tex T=src/tex/portfolio-2026-architecture-2.tex dc=article tt=Portfolio-2"
	@echo "   make render-template-tex-subfile T=src/tex/portfolio-2026-architecture_cv.tex D=src/tex/portfolio-2026-architecture.tex"

image-convert:
	./Make.sh _image_convert $(T) $(D)

image-process-autoproof:
	./Make.sh _image_process_autoproof $(T) $(D)

image-process-profile:
	./Make.sh _image_process_profile $(T) $(C) $(D)

image-process-profile-batch:
	./Make.sh _image_process_profile_batch $(T) $(C) $(D)

image-process-rawproof:
	./Make.sh _image_process_rawproof $(T) $(D)

image-process-sidecar:
	./Make.sh _image_process_sidecar $(T) $(D)

image-process-suite:
	./Make.sh _image_process_suite $(T) $(C) $(D)

image-shrink:
	./Make.sh _image_shrink $(T) $(D)

install-deps:
	./Make.sh _install_deps

obsidian-parser:
	./Make.sh _obsidian_parser

peripheral-scan:
	./Make.sh _peripheral_scan $(T)

render-template:
	./Make.sh _render_template "$(S)" "$(T)" "$(D)"

render-template-tex:
	./Make.sh _render_template_tex "$(T)" "$(dc)" "$(tt)"

render-template-tex-subfile:
	./Make.sh _render_template_tex_subfile "$(T)" "$(D)"

stats:
	./Make.sh _stats

qr-from-email:
	./Make.sh _qr_from_email "$(T)"

qr-from-url:
	./Make.sh _qr_from_url "$(T)"

qr-from-tele:
	./Make.sh _qr_from_tele "$(T)"

