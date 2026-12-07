# Advent of Code 2025 — Carbon Language
#
# The Carbon toolchain is NOT committed to this repo. It is pinned here by
# exact nightly version + URL + SHA-256, and fetched on demand into tools/.
# Building and running happen inside Docker (linux/amd64) because the
# official prebuilt toolchain is x86-64 only; the base image is pinned by
# digest.

CARBON_VERSION := 0.0.0-0.nightly.2026.12.07
CARBON_TAG     := v$(CARBON_VERSION)
CARBON_URL     := https://github.com/carbon-language/carbon-lang/releases/download/$(CARBON_TAG)/carbon_toolchain-$(CARBON_VERSION).tar.gz
CARBON_SHA256  := b710001ee5684be6662b393d0a617ec25dab6c77fca87b100dbd8fe6e0f0aa64
CARBON_DIR     := tools/carbon_toolchain-$(CARBON_VERSION)
CARBON_TARBALL := tools/carbon_toolchain-$(CARBON_VERSION).tar.gz

DOCKER_IMAGE   := gcc:14-bookworm@sha256:5e927c284bf55a7dc796262e311a0703344f62f41f5621eb56843111b1d37e15
PLATFORM       := linux/amd64

DAY ?= 1
INPUT := inputs/aoc2025_day$(DAY).in
BIN := build/day$(DAY).bin

.PHONY: toolchain build run clean

toolchain: $(CARBON_DIR)/bin/carbon

$(CARBON_TARBALL):
	curl -fL --retry 3 -o $@ $(CARBON_URL)
	echo "$(CARBON_SHA256)  $@" | shasum -a 256 -c -

$(CARBON_DIR)/bin/carbon: $(CARBON_TARBALL)
	tar -xzf $(CARBON_TARBALL) -C tools

build: toolchain
	mkdir -p build
	docker run --rm --platform $(PLATFORM) \
	  -v $(CURDIR)/$(CARBON_DIR):/carbon:ro \
	  -v $(CURDIR):/work -w /work \
	  --entrypoint /carbon/bin/carbon \
	  $(DOCKER_IMAGE) build --output=/work/$(BIN) day$(DAY)/day$(DAY).carbon

run: build
	docker run --rm -i --platform $(PLATFORM) \
	  -v $(CURDIR):/work -w /work \
	  --entrypoint /work/$(BIN) \
	  $(DOCKER_IMAGE) < $(INPUT)

clean:
	rm -rf build
	rm -rf $(CARBON_DIR) $(CARBON_TARBALL)
