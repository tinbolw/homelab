.PHONY: provision configure deploy build-nixos-image

provision:
	tofu -chdir=opentofu apply

configure:
	cd ansible && ansible-playbook site.yml

deploy: provision
	$(MAKE) configure

build-nixos-image:
	mkdir -p build
	nix --extra-experimental-features 'nix-command flakes' build \
		'path:./nixos#qcow2' --out-link build/nixos-image
	test -f build/nixos-image/nixos-template.qcow2
