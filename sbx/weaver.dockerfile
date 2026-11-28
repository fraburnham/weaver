ARG ELIXIR_VERSION
FROM elixir:${ELIXIR_VERSION}

# Setup CA for sandbox proxy
RUN mkdir -p /usr/local/share/ca-certificates /etc/ssl/certs \
    && update-ca-certificates

ENV SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    CURL_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt \
    REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt \
    NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt

# Setup sandbox agent user
RUN groupadd --gid 1000 agent \
    && useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash agent \
    && mkdir -p /home/agent/workspace /home/agent/.local/bin \
        /home/agent/.local/share /home/agent/.local/state \
        /home/agent/.config/weaver /home/agent/.docker/sandbox/locks \
    && chown -R agent:agent /home/agent

# Let the agent save env vars (why can't it use .bashrc directly?)
RUN touch /etc/sandbox-persistent.sh \
    && chown agent:agent /etc/sandbox-persistent.sh \
    && chmod 0644 /etc/sandbox-persistent.sh \
    && printf '%s\n' '. /etc/sandbox-persistent.sh' \
        > /etc/profile.d/sandbox-persistent.sh \
    && printf '%s\n' '. /etc/sandbox-persistent.sh' >> /home/agent/.bashrc

ENV HOME=/home/agent \
    PATH="/home/agent/.local/bin:${PATH}" \
    BASH_ENV=/etc/sandbox-persistent.sh

RUN apt update && apt install -y jq

USER agent

WORKDIR /home/agent

ENV MIX_ENV=prod

RUN wget https://github.com/fraburnham/weaver/archive/refs/heads/main.zip \
    && unzip main.zip \
    && cd weaver-main \
    && mkdir -p priv \
    && mix deps.get \
    && mix deps.compile \
    && mix compile

ENV WEAVER_PERSONAS_BASE_DIR=/home/agent/weaver-main/personas \
    WEAVER_TOOLS_BASE_DIR=/home/agent/weaver-main/tools

ENTRYPOINT [ "/home/agent/weaver-main/weaver" ]
