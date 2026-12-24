EXAMPLES := leaky-state encrypted-state ephemeral-secret s3-backend

export TF_VAR_state_passphrase ?= example-passphrase-for-tests

.PHONY: check fmt validate test

check: fmt validate test

fmt:
	tofu fmt -check -recursive

validate:
	@set -e; for dir in $(EXAMPLES); do \
		echo "== $$dir"; \
		tofu -chdir=$$dir init -backend=false -input=false > /dev/null; \
		tofu -chdir=$$dir validate; \
	done

test:
	bash verify.sh
