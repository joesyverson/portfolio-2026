# Portfolio

Repository for the development, storage, arrangement and dispatch of multimedia art, design and architecture work.

## Setup

Arch-Linux-based distributions only for now.

1. `pacman -S make`
2. `make install-deps`

## Structure

```bash
.
├── archive
├── cnf
├── dst
│   ├── pdf
│   │   ├── tex
│   │   └── typ
│   └── web
├── log
├── sandbox
│   └── portfolio-module-system
├── src
│   ├── blob
│   │   └── dst
│   ├── cad-cam
│   │   ├── cnf
│   │   └── dst
│   ├── dcim
│   │   ├── cnf
│   │   └── dst
│   ├── doc
│   │   ├── build
│   │   └── dst
│   ├── notes
│   │   ├── dst
│   │   ├── Pictures -> /home/joes/Pictures
│   │   └── res -> /home/joes/Documents/work/res/
│   ├── raster
│   │   └── dst
│   ├── vectors
│   │   └── dst
│   └── web
│       └── dst
├── tmp
├── util
│   ├── api
│   ├── obsidian-parser
│   │   ├── log
│   │   └── venv
│   └── tmpl
│       └── dst
└── venv
    ├── bin
    ├── include
    ├── lib
    │   └── python3.14
    ├── lib64 -> lib
    └── share
        └── pycam
```

## Function

```
$ make help

 COMMANDS
   back-up-src                                                                       Back this repo up, including ignored files
   compile-tex T=path/to/doc                                                         Make PDF of LaTeX markdown
   compile-scad-3d T=path/to/scad D=path/to/cnf                                      Make STL, GCode, PNG views of SCAD
   compile-typst T=path/to/doc                                                       Make PDF of Typst markdown
   document-convert T=path/to/doc                                                    Convert PDF to PNG
   document-separate T=path/to/doc D=firstPage,lastPage                              Extract pages from PDF to sub-PDF
   git-ls                                                                            List files tracked by Git
   git-sync-ignore                                                                   Drop ignored files from Git cache (forget them)
   help                                                                              Print this menu
   image-convert T=path/to/target D=endFileFormat                                    Convert image format
   image-process-autoproof T=path/to/target D=compressionPercent                     Output balance proof for raw image
   image-process-profile T=path/to/target C=path/to/profile D=compressionPercent     Output JPG from raw image using profile
   image-process-profile-batch T="'/path/to/target/BASHglob'"                        Process profile for a batch of images using BASH glob
                               C=path/to/profile  D=compressionPercent
   image-process-rawproof T=path/to/target D=compressionPercent                      Output processed JPG copy of raw image
   image-process-sidecar T=path/to/target D=compressionPercent                       Output JPG from raw image using sidecar profile
   image-process-suite T=path/to/target C=path/to/profile D=compressionPercent       Process autoproof, raw proof, profile and side car from raw image
   image-shrink T=path/to/target D=endPercentage                                     Shrink an image to percentage of original size
   install-deps                                                                      Install dependencies
   obsidian-parser                                                                   Find notes with art ideas, which are not tagged
   render-template S=source/template T=target/output/file D='Text data to render'    Interpolate text data into template
   render-template-tex T=target/output/file dc=documentClass tt=title                Interpolate variable props into new TeX
   render-template-tex-subfile T=target/output/file D='Parent TeX document path'     Interpolate main TeX document path into subfile

 EXAMPLES
   make compile-scad-3d T=src/cad/exp-01-staircase.scad D=src/cad/cnf/exp-01-staircase.cnf
   make document-convert T=src/doc/dst/portfolio-2026-architecture_model-pipeline_p2-2.pdf
   make document-separate T=src/doc/dst/portfolio-2026-architecture_model-pipeline.pdf D=2,2
   make image-convert T=src/dcim/buttressed-sketchbooks-and-fragments_iphone_1.jpg D=png
   make image-process-autoproof T=src/dcim/IMG_1346.CR3 D=50
   make image-process-profile T=src/dcim/IMG_1346.CR3 C=src/dcim/cnf/rawproof-CR3.pp3 D=50
   make image-process-profile-batch T="'src/dcim/IMG_02*.CR3'" C=src/dcim/cnf/testBatch-IMG_0268.CR3.pp3 D=50
   make image-process-rawproof T=src/dcim/IMG_1346.CR3 D=50
   make image-process-sidecar T=src/dcim/IMG_1346.CR3 D=50
   make image-process-suite T=src/dcim/test-IMG_1346.CR3 C=src/dcim/cnf/test-IMG_1346.CR3.pp3 D=50
   make image-shrink T=src/dcim/buttressed-sketchbooks-and-fragments_iphone_1.jpg D=50
   make render-template S=util/tmpl/tutorial.tmpl T=util/tmpl/dst/test2.txt D='just checking'
   make render-template-tex T=src/tex/portfolio-2026-architecture-2.tex dc=article tt=Portfolio-2
   make render-template-tex-subfile T=src/tex/portfolio-2026-architecture_cv.tex D=src/tex/portfolio-2026-architecture.tex
```

## Development Plan

1.
    1. Lay out a framework for handling native and imported media.
    2. Generate a mock presentation to guide future automation.
        - Script as you go.
        - Gather and install old code related to multimedia information processing.
        - Focus on
            - `LaTeX`
            - CAD
            - Photo processing

2.
    2. Extend existent libraries and create those that do not exist.
    3. Top-level framework for automatic generation and multimedia deployment of work (multi format printing, web, social media).



