# FROM fedora:44 AS jdk-downloader
# RUN install -d /sandbox/jvms
# COPY --chmod=0755 scripts/install-jdks.sh /usr/local/bin/
# RUN cd /sandbox/jvms && /usr/local/bin/install-jdks.sh 25

FROM fedora:44
ARG USERNAME=sandbox
ARG USER_UID=1000
ARG USER_GID=1000
ARG CLAUDE_CODE_NPM_PACKAGE=@anthropic-ai/claude-code
ARG GITHUB_COPILOT_NPM_PACKAGE=@github/copilot

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    HOME=/sandbox

RUN --mount=type=cache,target=/var/cache/dnf \
    dnf -y upgrade --setopt=keepcache=1 \
    && dnf -y install --setopt=keepcache=1 \
        alsa-lib-devel \
        bash-completion \
        cmake \
        cups-devel \
        diffutils \
        emacs-nox \
        fontconfig \
        freetype-devel \
        gcc \
        gcc-c++ \
        gdb \
        gh \
        git \
        git-lfs \
        glibc-devel \
        glibc-langpack-en \
        gmp-devel \
        golang \
        gperf \
        graphviz \
        hostname \
        htop \
        iproute \
        java-25-openjdk \
        java-25-openjdk-devel \
        java-25-openjdk-jmods \
        java-25-openjdk-static-libs \
        jq \
        libX11-devel \
        libXi-devel \
        libXrandr-devel \
        libXrender-devel \
        libXt-devel \
        libXtst-devel \
        libffi-devel \
        libstdc++-static \
        libtool \
        libzstd-devel \
        lsof \
        make \
        maven \
        ncurses \
        ncurses-devel \
        nftables \
        nodejs \
        npm \
        openssh-clients \
        openssl \
        openssl-devel \
        patch \
        pkgconf \
        procps-ng \
        python3 \
        python3-devel \
        python3-pip \
        python3-setuptools \
        python3-wheel \
        redhat-rpm-config \
        ripgrep \
        rsync \
        sqlite \
        strace \
        time \
        tmux \
        unzip \
        util-linux \
        wget \
        which \
        zip \
        zlib-devel

# Skip cleaning as we are using a mount
# RUN dnf clean all \
#     && rm -rf /var/cache/dnf

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -d ${HOME} ${USERNAME} \
    && usermod -aG wheel ${USERNAME} \
    && echo '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/90-wheel-nopasswd \
    && chmod 0440 /etc/sudoers.d/90-wheel-nopasswd

RUN install -d -o ${USERNAME} -g ${USERNAME} ${HOME}

COPY --chown=${USERNAME}:${USERNAME} --chmod=0755 scripts/install-jdks.sh scripts/clone-projects.sh /usr/local/bin/

# COPY --chown=${USERNAME}:${USERNAME} --from=jdk-downloader /sandbox/jvms /sandbox/jvms

COPY --chown=${USERNAME}:${USERNAME} dotfiles/.tmux.conf ${HOME}/.tmux.conf

RUN --mount=type=cache,target=/root/.npm npm install -g ${CLAUDE_CODE_NPM_PACKAGE} ${GITHUB_COPILOT_NPM_PACKAGE}
RUN npm cache clean --force

USER ${USERNAME}
WORKDIR ${HOME}

RUN cat >> ${HOME}/.bashrc <<'EOF'
export MX_PYTHON=python3
export ANTHROPIC_BASE_URL="https://inference.local"
export ANTHROPIC_API_KEY=unused
export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1
export JAVA_HOME=/usr/lib/jvm/java-25-openjdk
# export JAVA_HOME=/sandbox/jvms/openjdk-25
# export PATH=/sandbox/jvms/openjdk-25/bin:${PATH}

alias claudex="claude --dangerously-skip-permissions --bare"

# # First-run setup
# SETUP_FLAG="${HOME}/.first-run-complete"
# if [ ! -f "${SETUP_FLAG}" ]; then
#     echo "=== First run detected, performing initial setup ==="

#     echo "=== Cloning projects ==="
#     if cd "${HOME}" && /usr/local/bin/clone-projects.sh; then
#         touch "${SETUP_FLAG}"
#     else
#         echo "Setup failed"
#     fi
#     echo "=== First run setup complete ==="
#     cd "${HOME}"
# fi
EOF

CMD ["bash"]