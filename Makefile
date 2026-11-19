# Build:   make            -> build/template.pdf
# Emblem:  make logo       -> assets/nju-emblem-purple.pdf (downloaded, not redistributed here)
# Any deck: make DECK=main -> build/main.pdf
DECK     ?= template
# -g: make already decided a rebuild is needed (e.g. a new file in assets/), so latexmk must run.
LATEXMK  := latexmk -g -xelatex -interaction=nonstopmode -file-line-error -outdir=build
LOGO     := assets/nju-emblem-purple.pdf
LOGO_URL := https://raw.githubusercontent.com/iori2333/njubeamer/709140981b78bd476b50083c5bf10502e3808f59/assets/logos/nju-emblem-purple.pdf

.PHONY: all logo clean

all: build/$(DECK).pdf

build/$(DECK).pdf: $(DECK).tex beamerthemeGroupReport.sty $(wildcard assets/*)
	$(LATEXMK) $(DECK).tex

logo: $(LOGO)

$(LOGO):
	@mkdir -p assets
	curl -fsSL -o $@ $(LOGO_URL)

clean:
	rm -rf build
