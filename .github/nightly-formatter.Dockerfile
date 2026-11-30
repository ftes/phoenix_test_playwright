FROM hexpm/elixir:1.20.5-erlang-29.1.3-debian-trixie-20261123@sha256:90396d7a201a288d2ccfc90c5f779f0487e2038bb36448b8994d3f4d64c13910

WORKDIR /app
ENV MIX_ENV=test
COPY .formatter.exs mix.exs mix.lock ./
COPY config/ config/
RUN mix local.hex --force && mix local.rebar --force && mix deps.get --only test && mix deps.compile
RUN printf 'nil\n' | mix format --stdin-filename lib/example.ex -
