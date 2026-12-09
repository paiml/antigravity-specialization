# Coursera Labs image for C2: TDD with Google Antigravity (slugify Red-Green-Refactor).
# Digest-pinned stdlib-only Rust crate, offline-warmed so `cargo test --offline`
# runs with zero network access.
# Learner container ships only starter/ (never solution/); learners run `./check.sh`
# inside the container, while `check.sh --self-test` runs in a repo checkout where
# `lab/solution/` lives.
#
# Tool manifest (all verified present below):
#   - Base image (rust:1.95-slim): sh, bash, cargo, rustc, awk, sha256sum,
#     mktemp, nice, cat, rm, dirname, pwd, chmod, cp, mkdir, printf
FROM rust:1.95-slim@sha256:e14e87345b4d5964ddcc3491d27ee046a0f23820f340c3c1e24da6880141f7c0

ENV CARGO_TERM_COLOR=never
ENV CARGO_HOME=/home/learner/.cargo

RUN useradd -m -s /bin/bash learner \
    && mkdir -p /home/learner/.cargo \
    && chown -R learner:learner /home/learner/.cargo

# Verify every tool called by lab/check.sh is present in the image.
RUN for tool in sh bash cargo rustc awk sha256sum mktemp nice cat rm dirname pwd chmod cp mkdir printf; do \
      command -v "$tool" >/dev/null 2>&1 || { echo "missing required tool: $tool" >&2; exit 1; }; \
    done

WORKDIR /home/learner/lab

COPY --chown=learner:learner starter/ ./starter/
COPY --chown=learner:learner check.sh ./check.sh
COPY --chown=learner:learner README.md ./README.md
# Coursera Labs VS Code setting to open README.md in markdown preview.
COPY --chown=learner:learner .vscode/ ./.vscode/

RUN chmod +x /home/learner/lab/check.sh

USER learner

# Compile starter + test harness offline (must succeed; never swallows errors).
RUN cd /home/learner/lab/starter && cargo test --offline --no-run
