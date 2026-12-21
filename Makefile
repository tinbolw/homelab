.PHONY: provision configure deploy

provision:
	tofu -chdir=opentofu apply

configure:
	cd ansible && ansible-playbook site.yml

deploy: provision
	$(MAKE) configure