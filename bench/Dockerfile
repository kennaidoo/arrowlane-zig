FROM debian:bookworm-slim AS build

RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl jq xz-utils \
 && rm -rf /var/lib/apt/lists/*

# The latest nightly, pinned by version and by sha256. A nightly build is not in the
# release index, so its checksum is recorded here instead of being looked up. Bumping
# the compiler is a deliberate commit that changes both values.
ARG ZIG_VERSION=0.18.0-dev.828+9da287565
ARG ZIG_SHA256=c373b28bf1fb56e1b0f5e706b5a984c35503ea4f0fd36638bdd81ea8c4c47095
RUN curl -fsSL "https://ziglang.org/builds/zig-x86_64-linux-${ZIG_VERSION}.tar.xz" \
      -o /tmp/zig.tar.xz \
 && echo "${ZIG_SHA256}  /tmp/zig.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/zig.tar.xz -C /opt \
 && ln -s "/opt/zig-x86_64-linux-${ZIG_VERSION}/zig" /usr/local/bin/zig

WORKDIR /src
COPY build.zig build.zig.zon ./
COPY src ./src
COPY tools ./tools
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
