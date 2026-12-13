SHELL := /bin/bash
BASE ?= build/ubuntu-base-24.04.4-base-amd64.tar.gz
SIZE ?= 1G

.PHONY: all clean
all: build/sfos.ext4

build/ubuntu-base-24.04.4-base-amd64.tar.gz:
	@mkdir -p build
	curl --fail --location --retry 3 -o "$@.part" "https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/$(@F)"
	mv "$@.part" "$@"

build/sfos.ext4: $(BASE) filesystem.sh Makefile $(shell find overlay -type f)
	bash filesystem.sh "$<" "$@" "$(SIZE)"

clean:
	rm -rf build
