# ---- Build stage ----
FROM elixir:1.19.5-otp-28-alpine AS build

RUN apk add --no-cache build-base git

WORKDIR /app

ENV MIX_ENV=prod

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get --only prod
RUN mix deps.compile

COPY config config
COPY priv priv
COPY lib lib

RUN mix release

# ---- Runtime stage ----
FROM elixir:1.19.5-otp-28-alpine AS runtime

RUN apk add --no-cache libstdc++ openssl ncurses-libs wget

WORKDIR /app

COPY --from=build /app/_build/prod/rel/backend ./

ENV PHX_SERVER=true
ENV ELIXIR_DISTRIBUTION=name

EXPOSE 4000 6370-6380

CMD ["bin/backend", "start"]