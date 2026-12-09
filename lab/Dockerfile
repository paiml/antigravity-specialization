# Coursera Labs image for C2: TDD with Google Antigravity (slugify Red-Green-Refactor).
# Stdlib-only Rust crate: offline-warmed so `cargo test --offline` works with zero network.
FROM rust:1-slim-bookworm

ENV CARGO_TERM_COLOR=never

RUN useradd -m -s /bin/bash learner

WORKDIR /home/learner/lab

COPY --chown=learner:learner starter/ ./starter/
COPY --chown=learner:learner check.sh ./check.sh
COPY --chown=learner:learner README.md ./README.md
COPY --chown=learner:learner .vscode/ ./.vscode/

RUN chmod +x /home/learner/lab/check.sh

USER learner

# Warm build artifacts offline so the first learner `cargo test --offline` is fast.
RUN cd /home/learner/lab/starter && cargo build --offline --tests -q || true
