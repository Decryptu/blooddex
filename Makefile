# blooddex: `make` builds out/blooddex, `make test` runs unit tests and checks every sprite,
# `make run ARGS="pikachu --shiny"` runs it.

BLOOD ?= blood
OPT ?= s
LTO ?= full
OUT := out
DATA := src/pokedex.blood
# The directories are listed too: their times change when a sprite is added or removed.
ASSETS := assets/pokemon.json $(shell find assets/colorscripts ! -name .DS_Store)
SOURCES := package.blood $(filter-out $(DATA),$(wildcard src/*.blood))

all: $(OUT)/blooddex

$(OUT):
	mkdir -p $@

$(OUT)/generate: tools/generate/package.blood tools/generate/src/main.blood | $(OUT)
	cd tools/generate && $(BLOOD) build --opt 2 -o $(CURDIR)/$@

$(DATA): $(OUT)/generate $(ASSETS)
	$(OUT)/generate assets/pokemon.json assets/colorscripts $@

$(OUT)/blooddex: $(SOURCES) $(DATA) | $(OUT)
	$(BLOOD) build --opt $(OPT) --lto $(LTO) -o $@
	strip $@
ifeq ($(shell uname -s),Darwin)
	codesign -f -s - $@
endif

test: $(OUT)/blooddex
	$(BLOOD) test
	./test.sh $(OUT)/blooddex

run: $(OUT)/blooddex
	$(OUT)/blooddex $(ARGS)

clean:
	rm -rf $(OUT) $(DATA) .blood tools/generate/.blood

.PHONY: all test run clean
