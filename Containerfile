FROM fedora:44
ARG USERNAME=sandbox
ARG USER_UID=1000
ARG USER_GID=1000
ARG CLAUDE_CODE_NPM_PACKAGE=@anthropic-ai/claude-code
ARG GITHUB_COPILOT_NPM_PACKAGE=@github/copilot

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    HOME=/sandbox \
    MX_PYTHON=python3

RUN dnf -y upgrade --refresh \
    && dnf -y install \
        bash-completion \
        cmake \
        diffutils \
        fontconfig \
        freetype-devel \
        gcc \
        gcc-c++ \
        gdb \
        git \
        git-lfs \
        glibc-devel \
        glibc-langpack-en \
        gmp-devel \
        golang \
        gperf \
        graphviz \
        hostname \
        jq \
        libX11-devel \
        libXt-devel \
        libXrender-devel \
        libffi-devel \
        libstdc++-static \
        libtool \
        libzstd-devel \
        lsof \
        make \
        ncurses \
        ncurses-devel \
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
        unzip \
        util-linux \
        wget \
        which \
        zip \
        zlib-devel \
        emacs-nox \
        gh \
        nftables \
        iproute

RUN dnf clean all \
    && rm -rf /var/cache/dnf

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -d ${HOME} ${USERNAME} \
    && usermod -aG wheel ${USERNAME} \
    && echo '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/90-wheel-nopasswd \
    && chmod 0440 /etc/sudoers.d/90-wheel-nopasswd

RUN install -d -o ${USERNAME} -g ${USERNAME} ${HOME} ${HOME}/jvms

COPY --chown=${USERNAME}:${USERNAME} scripts/install-jdks.sh /usr/local/bin/install-jdks.sh
RUN chmod 0755 /usr/local/bin/install-jdks.sh

COPY --chown=${USERNAME}:${USERNAME} scripts/clone-projects.sh /usr/local/bin/clone-projects.sh
RUN chmod 0755 /usr/local/bin/clone-projects.sh

RUN npm install -g ${CLAUDE_CODE_NPM_PACKAGE} ${GITHUB_COPILOT_NPM_PACKAGE}

USER ${USERNAME}
WORKDIR ${HOME}

RUN cat >> ${HOME}/.bashrc <<'EOF'
export ANTHROPIC_BASE_URL="https://inference.local"
export ANTHROPIC_API_KEY=unused
export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1
export JAVA_HOME=${HOME}/jvms/openjdk-25
export PATH=${JAVA_HOME}/bin:${PATH}

# First-run setup
SETUP_FLAG="${HOME}/.first-run-complete"
if [ ! -f "${SETUP_FLAG}" ]; then
    echo "=== First run detected, performing initial setup ==="
    
    echo "=== Cloning projects ==="
    if cd "${HOME}" && /usr/local/bin/clone-projects.sh; then
        touch "${SETUP_FLAG}"
    else
        echo "Setup failed"
    fi
    echo "=== First run setup complete ==="
    cd "${HOME}"
fi
EOF

RUN curl -fsSL https://get.sdkman.io | bash \
    && source "${HOME}/.sdkman/bin/sdkman-init.sh" \
    && sdk install maven \
    && sdk flush archives \
    && sdk flush temp

RUN cd "${HOME}/jvms" && /usr/local/bin/install-jdks.sh 25

CMD ["bash"]