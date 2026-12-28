.PHONY: all dark print web-docs png clean

HERE := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
TYPST ?= typst
TYPST_FLAGS = --root $(HERE) --font-path $(HERE)fonts --ignore-system-fonts

PRODUCTS = \
	rook-full \
	rook-mini \
	lymb \
	chuk \
	gryp \
	knub \
	skul \
	nerv \
	pad \
	nogn \
	hart \
	frog \
	kywy \
	torc

DARK_PDFS  = $(patsubst %, %-manual.pdf, $(PRODUCTS))
PRINT_PDFS = $(patsubst %, %-manual-print.pdf, $(PRODUCTS))
WEB_DIR    = ../../web/public/docs/manuals

all: dark print

dark: $(DARK_PDFS)

print: $(PRINT_PDFS)

%-manual.pdf: %.typ lib/pilot-manual.typ lib/ikea.typ
	cd $(HERE) && $(TYPST) compile $(TYPST_FLAGS) $< $@

%-manual-print.pdf: %.typ lib/pilot-manual.typ lib/ikea.typ
	cd $(HERE) && $(TYPST) compile $(TYPST_FLAGS) --input stock=light $< $@

web-docs: all
	mkdir -p $(HERE)$(WEB_DIR)
	cp $(DARK_PDFS) $(PRINT_PDFS) $(HERE)$(WEB_DIR)/

png: $(patsubst %, %.typ, $(PRODUCTS))
	mkdir -p $(HERE)out
	for p in $(PRODUCTS); do \
		$(TYPST) compile $(TYPST_FLAGS) --ppi 130 $(HERE)$$p.typ "$(HERE)out/$$p-p{0p}.png"; \
	done

clean:
	rm -rf $(DARK_PDFS) $(PRINT_PDFS) $(HERE)out
