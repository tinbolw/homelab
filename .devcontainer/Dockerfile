FROM mcr.microsoft.com/devcontainers/base:resolute

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gnupg tmux \
    && rm -rf /var/lib/apt/lists/*

RUN install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://get.opentofu.org/opentofu.gpg -o /etc/apt/keyrings/opentofu.gpg \
    && curl -fsSL https://packages.opentofu.org/opentofu/tofu/gpgkey -o /tmp/opentofu-repo.asc \
    && gpg --batch --dearmor -o /etc/apt/keyrings/opentofu-repo.gpg /tmp/opentofu-repo.asc \
    && rm /tmp/opentofu-repo.asc \
    && chmod 0644 /etc/apt/keyrings/opentofu*.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/opentofu.gpg,/etc/apt/keyrings/opentofu-repo.gpg] https://packages.opentofu.org/opentofu/tofu/any/ any main" \
        > /etc/apt/sources.list.d/opentofu.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends tofu \
    && tofu version \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update \
    && apt-get install -y --no-install-recommends ansible-core ansible-lint \
    && rm -rf /var/lib/apt/lists/* \
    && ansible --version \
    && ansible-playbook --version \
    && ansible-lint --version
