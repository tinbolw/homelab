.PHONY: provision deploy build-nixos-image configure-nixos

build-nixos-image:
	mkdir -p build
	nix --extra-experimental-features 'nix-command flakes' build \
		'path:./nixos#qcow2' --out-link build/nixos-image
	test -f build/nixos-image/nixos-template.qcow2

provision: build-nixos-image
	tofu -chdir=opentofu apply

ACTION ?= switch
configure-nixos:
	@sh scripts/configure-nixos.sh "$(ACTION)"

deploy: provision
	$(MAKE) configure-nixos
