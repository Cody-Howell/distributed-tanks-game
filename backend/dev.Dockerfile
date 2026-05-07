FROM elixir:1.19.5-otp-28-alpine

RUN apk add --no-cache build-base git

WORKDIR /app

ENV MIX_ENV=dev

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get

COPY config config
COPY lib lib
COPY priv priv

EXPOSE 4000

CMD ["mix", "phx.server"]
