FROM debian:trixie-backports
# TODO: Update above image to latest version when using
LABEL Maintainer="Anthony Tilelli"

# Make debian non interactive
ENV DEBIAN_FRONTEND=noninteractive

# Install en_US.utf8 (tested for debian 13)
RUN apt-get update && apt-get install -y locales && rm -rf /var/lib/apt/lists/* \
	&& localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
ENV LANG=en_US.utf8

# Install Tools
# gpg        -> Needed for signed commits
# libatomic1 -> Needed for pre-commit markdownlint-cli2
# Shellckeck -> Used by pre-commit
RUN apt-get update && apt-get install -y --no-install-recommends \
    gpg \
    libatomic1 \
    shellcheck \
    git \
    wget \
    sudo \
    vim \
    bash-completion \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Switch to vscode user for uv and tools installation
RUN useradd -ms /bin/bash vscode && \
    echo "vscode ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers.d/vscode && \
    chmod 440 /etc/sudoers.d/vscode

USER vscode

# Install uv (Python package manager) as vscode user
RUN wget -qO- https://astral.sh/uv/install.sh | sh

# Pre-install tools with uv and set up the bash completion
RUN /home/vscode/.local/bin/uv tool install pre-commit && \
    /home/vscode/.local/bin/uv generate-shell-completion bash >> ~/.bashrc && \
    /home/vscode/.local/bin/uvx --generate-shell-completion bash >> ~/.bashrc && \
    /home/vscode/.local/bin/uv tool install detect-secrets && \
    /home/vscode/.local/bin/uv cache clean
