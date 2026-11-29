SHELL := bash
.SUFFIXES:
.DELETE_ON_ERROR:
.PHONY: gate gate-rust gate-nopython gate-lint gate-scan gate-test coverage pv

# gate: what CI runs. No agent, no login and no network are needed.
gate: gate-nopython gate-lint gate-scan gate-rust gate-test

gate-nopython:
	@scripts/gate-nopython.sh

gate-lint:
	@scripts/gate-lint.sh

gate-scan:
	@scripts/gate-scan.sh

gate-rust:
	@scripts/gate-rust.sh

gate-test:
	@tests/run-tests.sh

# coverage: line coverage of the shell code, from bash xtrace (an approximation, lines not branches).
coverage:
	@scripts/coverage.sh

# pv: validate the formal contract (needs the pv binary).
pv:
	pv validate contracts/slugify-v1.yaml
	@for f in slugify/contracts/slugify-*.yaml; do pv validate $$f && pv audit $$f --binding slugify/contracts/binding.yaml || exit 1; done
	pv verify-bindings slugify/contracts/binding.yaml --crate-name slugify
