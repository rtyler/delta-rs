
.PHONY: help
help: ## Show this help
	@egrep -h '\s##\s' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'


export CARGO_INCREMENTAL = 0
export RUSTFLAGS = -C debuginfo=line-tables-only
export PATH :=$(HOME)/.cargo/bin:$(PATH)

.PHONY: clean lint check test

clean: ## Clean up 
	cd .. && \
	$(MAKE) clean && \
	cargo clean && \
	rm -f Cargo.lock

lint: ## Run the cargo-based lint and clippy
	cd .. && \
	$(MAKE) setup-dat && \
	cargo clippy \
		--features azure,datafusion,s3,gcs,glue \
		--tests

check: ## Run cargo checks
	cd ../ && \
	$(MAKE) setup-dat && \
	(cd crates/core && cargo build) && \
		cargo check --no-default-features --features rustls


test: ## Run various flavors of cargo test
	cd .. && \
	$(MAKE) setup-dat && \
	cargo test && \
	cargo test --features datafusion,azure,s3


doc: ## Generate documentation
	cd .. && \
	$(MAKE) setup-dat && \
	cargo doc \
		--features azure,datafusion,s3,gcs,glue
