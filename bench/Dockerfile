FROM debian:bookworm-slim AS build

RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl jq xz-utils \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY tools ./tools

# The nightly pin and its sha256 live in tools/fetch-zig.sh. That script tries the
# official builds URL, then the official community mirror list. A nightly build is
# not in the release index, so the sha256 is the trust anchor.
RUN bash tools/fetch-zig.sh /opt \
 && ln -s /opt/current/zig /usr/local/bin/zig

COPY build.zig build.zig.zon ./
COPY src ./src
COPY include ./include
COPY LICENSE ./

RUN --mount=type=cache,target=/src/.zig-cache \
    --mount=type=cache,target=/src/vendor \
    bash tools/fetch-zstd.sh \
 && zig build -Doptimize=ReleaseSafe -Dstrip=true -Dc-abi=false \
      -Dtarget=x86_64-linux-musl \
 && mkdir -p /out \
 && cp zig-out/bin/arrowlane-zig /out/arrowlane-zig

FROM scratch

COPY --from=build /out/arrowlane-zig /arrowlane-zig
USER 65532
ENTRYPOINT ["/arrowlane-zig"]
