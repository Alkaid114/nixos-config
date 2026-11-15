FLAKE = .
HOST = asus-tx5pro
USER = alkaid
MNT = /mnt

.PHONY: switch test boot \
        switch-hm test-hm build-hm \
        update update-input format check \
        gc optimise show \
        copy-flake gen-hardware check-hardware confirm-mounts install \
        script help

.DEFAULT_GOAL := help

AMBER ?= nix shell 'nixpkgs\#amber-lang' -c amber

# — Repo —
script:   ## rebuild scripts/ops.sh from scripts/ops.ab
	@$(AMBER) build scripts/ops.ab scripts/ops.sh
	@chmod +x scripts/ops.sh

# — NixOS —
switch:   ## rebuild & switch to new generation
	@scripts/ops.sh switch

test:     ## build but don't switch (activates in memory)
	@scripts/ops.sh test

boot:     ## rebuild & set as boot default
	@scripts/ops.sh boot

# — Home Manager —
switch-hm:    ## rebuild home-manager
	@scripts/ops.sh switch-hm

test-hm:      ## build & activate for current session only
	@scripts/ops.sh test-hm

build-hm:     ## build without activating
	@scripts/ops.sh build-hm

# — Flake Management —
update:       ## update all flake inputs
	@scripts/ops.sh update

update-input: ## update a specific input (usage: make update-input name=nixpkgs)
	@scripts/ops.sh update-input $(name)

format:       ## format all .nix files
	@scripts/ops.sh format

check:        ## evaluate flake & check for errors
	@scripts/ops.sh check

show:         ## show flake outputs
	@scripts/ops.sh show

# — Store Maintenance —
gc:           ## garbage collect old generations
	@scripts/ops.sh gc

optimise:     ## deduplicate nix store
	@scripts/ops.sh optimise

# — LiveCD Deployment —
copy-flake:  ## copy flake to target (exclude .git, result, .direnv)
	@scripts/ops.sh copy-flake

gen-hardware: ## generate hardware-config & write into this flake
	@scripts/ops.sh gen-hardware

check-hardware:
	@scripts/ops.sh check-hardware

confirm-mounts:
	@scripts/ops.sh confirm-mounts

install: ## check, confirm, copy, then install (run after gen-hardware)
	@scripts/ops.sh install

# — Utility —
help:         ## show this help
	@scripts/ops.sh help
