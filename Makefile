.PHONY: provision deploy build-nixos-image configure-nixos

provision:
	tofu -chdir=opentofu apply

deploy: provision

build-nixos-image:
	mkdir -p build
	nix --extra-experimental-features 'nix-command flakes' build \
		'path:./nixos#qcow2' --out-link build/nixos-image
	test -f build/nixos-image/nixos-template.qcow2

ACTION ?= switch
configure-nixos:
	@sh scripts/configure-nixos.sh "$(ACTION)"
