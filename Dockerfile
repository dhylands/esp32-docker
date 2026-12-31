FROM gcc:15

# You can use `apt list PACKAGE` to determine the exact version.

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt install -y \
        runit \
        sudo \
        python3 \
        python3-pip \
        python3-venv \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /tmp/* \
    && rm -rf /var/tmp/*

# Modern Ubuntu/Debian blocks system-wide pip installs (PEP 668).
# Create and activate a virtual environment via PATH:
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN pip3 install -U setuptools>=75 \
    && pip3 install --upgrade pip==25.1.1 \
    && pip3 install \
        pyyaml>=6.0.1

# RUN echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

WORKDIR /root

# Enable color support in the container environment
ENV TERM=xterm-256color

# Add git branch helper and colorized PS1
# 1;32  is bright green (for the username)
# 1;34  is broght blue (for the path)
# 2;32  is dim green (for the branch name)
# Append custom PS1 to system-wide bashrc (applies to root and all users)
RUN cat << 'EOF' >> /etc/bash.bashrc
parse_git_branch() {
    git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/ (\1)/'
}
export PS1="\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[2;32m\]\$(parse_git_branch)\[\e[0m\]\$ "
EOF

COPY entrypoint.sh /usr/bin
ENTRYPOINT [ "/usr/bin/entrypoint.sh" ]
