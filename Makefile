# report-beamer: build, test and package the GroupReport theme. Output goes to build/.
#
#   make                   build/template.pdf (same as make template)
#   make DECK=main         build/main.pdf from main.tex
#   make examples          every examples/*.tex with a \documentclass -> build/examples/<name>.pdf
#   make manual            docs/manual.tex -> build/manual.pdf
#   make test              tests/check.sh, every default variant (see that file)
#   make test VARIANTS="default serif"   only these variants
#   make dist              build/report-beamer-v$(VERSION).zip for Overleaf "Upload Project"; it is
#                          unpacked into build/dist-check/ and compiled there to prove it works
#   make ctan              build/groupreport-ctan.zip in CTAN layout (prepared only, not uploaded)
#   make clean             remove build/
#
# Examples and the manual are compiled from inside their own folder, with this folder put first
# on TEXINPUTS so that they find the theme. By hand, from inside examples/:
#   TEXINPUTS=..: latexmk -xelatex defense.tex
# The manual also sees build/examples/ on TEXINPUTS (to show pages of the example decks), so
# make manual builds the examples first.
# Steps without sources (no examples/ or docs/manual.tex yet) print a note and do nothing.
# Every latexmk run is limited to $(TIMEOUT) seconds when a timeout command is available.
# On macOS, where TeX Live's biber may fail to start ("extracting arm64 binary with lipo
# failed"), scripts/biber-shim.sh puts a copy thinned to this machine first on PATH for each
# latexmk run (it prints nothing, and changes nothing, where biber works, e.g. on Linux).
# The NJU emblem comes from the njuvisual package (TeX Live); nothing is downloaded.

VERSION      ?= 2.0.0
DECK         ?= template
VARIANTS     ?=
EXAMPLES_DIR ?= examples
MANUAL_TEX   ?= docs/manual.tex
TIMEOUT      ?= 600

MAKEFLAGS += --no-builtin-rules
.SUFFIXES:
# A failed latexmk run must not leave a PDF that looks up to date.
.DELETE_ON_ERROR:

TIMEOUT_CMD := $(shell if command -v timeout >/dev/null 2>&1; then echo timeout $(TIMEOUT); \
                 elif command -v gtimeout >/dev/null 2>&1; then echo gtimeout $(TIMEOUT); fi)
# -g: make already decided a rebuild is needed (e.g. a new file in assets/), so latexmk must run.
# The PATH prefix is empty unless biber needs the macOS workaround (see above).
LATEXMK  := PATH="$$(bash '$(CURDIR)/scripts/biber-shim.sh')$$PATH" \
            $(TIMEOUT_CMD) latexmk -g -xelatex -interaction=nonstopmode -file-line-error
THEME    := $(wildcard beamer*themeGroupReport.sty)
# This folder first; the trailing ':' keeps TeX's default search path.
TEXPATH   = TEXINPUTS="$(CURDIR):$(1)$${TEXINPUTS:+$$TEXINPUTS:}"

EX_DIR       := $(abspath $(EXAMPLES_DIR))
EX_SRCS      := $(shell grep -l '^[^%]*\\documentclass' $(EX_DIR)/*.tex 2>/dev/null)
EX_PDFS      := $(patsubst $(EX_DIR)/%.tex,build/examples/%.pdf,$(EX_SRCS))
EX_DEPS      := $(filter-out $(EX_SRCS),$(shell find $(EX_DIR) -type f ! -name '.*' 2>/dev/null))
MANUAL_ABS   := $(abspath $(MANUAL_TEX))
MANUAL_DIR   := $(patsubst %/,%,$(dir $(MANUAL_ABS)))
MANUAL_JOB   := $(basename $(notdir $(MANUAL_ABS)))
MANUAL_FOUND := $(wildcard $(MANUAL_ABS))
MANUAL_DEPS  := $(if $(MANUAL_FOUND),$(filter-out $(MANUAL_ABS),$(shell find $(MANUAL_DIR) -type f ! -name '.*' 2>/dev/null)))
PACKAGE_ENV   = VERSION=$(VERSION) EXAMPLES_DIR=$(EXAMPLES_DIR) MANUAL_TEX=$(MANUAL_TEX) \
                MANUAL_PDF=build/manual.pdf TIMEOUT=$(TIMEOUT)

.PHONY: all template examples manual test dist ctan clean

all: build/$(DECK).pdf

template: build/template.pdf

# Decks in this folder (template.tex, main.tex, ...).
build/%.pdf: %.tex $(THEME) $(wildcard assets/*)
	$(call TEXPATH,) $(LATEXMK) -outdir=$(@D) $<

examples: $(EX_PDFS)
ifeq ($(strip $(EX_SRCS)),)
	@printf '%s\n' "examples: no .tex with \\documentclass in $(EXAMPLES_DIR)/ yet - skipped"
endif

$(EX_PDFS): build/examples/%.pdf: $(EX_DIR)/%.tex $(THEME) $(EX_DEPS)
	@mkdir -p build/examples
	cd $(EX_DIR) && $(call TEXPATH,) $(LATEXMK) -outdir=$(CURDIR)/build/examples $(notdir $<)

ifneq ($(MANUAL_FOUND),)
manual: build/manual.pdf

build/manual.pdf: $(MANUAL_ABS) $(THEME) $(MANUAL_DEPS) | $(EX_PDFS)
	@mkdir -p build/manual
	cd $(MANUAL_DIR) && $(call TEXPATH,$(CURDIR)/build/examples:) $(LATEXMK) -outdir=$(CURDIR)/build/manual $(notdir $<)
	cp build/manual/$(MANUAL_JOB).pdf $@
else
manual:
	@printf '%s\n' "manual: $(MANUAL_TEX) does not exist yet - skipped"
endif

test:
	EXAMPLES_DIR=$(EX_DIR) MANUAL_TEX=$(MANUAL_ABS) bash tests/check.sh $(VARIANTS)

dist:
	@$(PACKAGE_ENV) bash scripts/package.sh dist

ctan: $(if $(MANUAL_FOUND),build/manual.pdf)
	@$(PACKAGE_ENV) bash scripts/package.sh ctan

clean:
	rm -rf build
