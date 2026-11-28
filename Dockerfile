FROM elixir:1.20.4

RUN curl -fsSL https://get.docker.com -o get-docker.sh \
    && sh get-docker.sh

WORKDIR /weaver

COPY mix.* .

RUN mix deps.get && mix deps.compile

COPY . .

RUN mix compile

ENV WEAVER_PERSONAS_BASE_DIR=/weaver/personas \
    WEAVER_TOOLS_BASE_DIR=/weaver/tools \
    WEAVER_PERSONA=coding-agent

ENTRYPOINT ["/weaver/weaver"]

# Stuff to think about:
# - Where should personas come from in the kit?
#   I suppose in the base image they can be defaulted
#   How do mounts work with sbx kits?
# - Where should tools come from in the kit?
#   Specifically what about tools I start in docker? Should those be part of this kit? All this sandboxing kills the easy flexibility I had...
# - Auth means I'll need to bind to ports even if I don't need them...
#   OH SHIT! I can't bind to ports pointlessly because I only need them temporarily. So this sandbox method doesn't work for weaver
