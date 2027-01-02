.PHONY: provision deploy build-nixos-image configure-nixos check-declared-nixos-hosts check-managed-nixos-hosts generate-sops-yaml update-keys

build-nixos-image:
	mkdir -p build
	nix --extra-experimental-features 'nix-command flakes' build \
		'path:./nixos#qcow2' --out-link build/nixos-image --json > build/nixos-image.json
	test -f build/nixos-image/nixos-template.qcow2
	jq -e '.[0].drvPath | strings | endswith(".drv")' build/nixos-image.json > /dev/null

provision:
	sops exec-env --same-process opentofu/secrets.yaml 'tofu -chdir=opentofu apply'

check-declared-nixos-hosts:
	@python3 scripts/check-declared-nixos-hosts.py

check-managed-nixos-hosts:
	@python3 scripts/check-managed-nixos-hosts.py

ACTION ?= switch
.NOTPARALLEL: configure-nixos
configure-nixos: check-declared-nixos-hosts check-managed-nixos-hosts
	@python3 scripts/configure-nixos.py "$(ACTION)"

deploy: build-nixos-image
	$(MAKE) check-declared-nixos-hosts
	$(MAKE) provision
	$(MAKE) generate-sops-yaml
	$(MAKE) configure-nixos

generate-sops-yaml: check-managed-nixos-hosts
	@python3 scripts/generate-sops-yaml.py
	
update-keys:
	find . -type f -name "secrets.yaml" -exec sops updatekeys {} \;
