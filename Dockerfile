ARG EH_VERSION=5.0.0
ARG EHDN_VERSION=0.9.0

FROM debian:12-slim AS fetch
ARG EH_VERSION
ARG EHDN_VERSION
ARG EH_SHA256=ebf3ec0ace6e6e3bbce12c26463da5d9f8e16374eff1ad10f0f1a9123050fa86
ARG EHDN_SHA256=966d0bfef2818ad97396e9ac93ef48ced05f317c65d84c9c37f9ee0e05d0417d

RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends curl ca-certificates binutils && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN curl -fL -o eh.tar.gz \
      "https://github.com/Illumina/ExpansionHunter/releases/download/v${EH_VERSION}/ExpansionHunter-v${EH_VERSION}-linux_x86_64.tar.gz" && \
    echo "${EH_SHA256}  eh.tar.gz" | sha256sum -c - && \
    curl -fL -o ehdn.tar.gz \
      "https://github.com/Illumina/ExpansionHunterDenovo/releases/download/v${EHDN_VERSION}/ExpansionHunterDenovo-v${EHDN_VERSION}-linux_x86_64.tar.gz" && \
    echo "${EHDN_SHA256}  ehdn.tar.gz" | sha256sum -c - && \
    mkdir -p /staging && \
    tar -xzf eh.tar.gz && \
    tar -xzf ehdn.tar.gz && \
    cp "ExpansionHunter-v${EH_VERSION}-linux_x86_64/bin/ExpansionHunter" /staging/ && \
    cp "ExpansionHunterDenovo-v${EHDN_VERSION}-linux_x86_64/bin/ExpansionHunterDenovo" /staging/ && \
    strip --strip-unneeded /staging/ExpansionHunter /staging/ExpansionHunterDenovo

FROM debian:12-slim
LABEL org.opencontainers.image.source="https://github.com/sa-lee/str_tools_docker" \
      org.opencontainers.image.description="Illumina ExpansionHunter and ExpansionHunterDenovo, binaries on PATH"

RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends libcurl4 ca-certificates && \
    rm -rf /var/lib/apt/lists/* /usr/share/doc /usr/share/man

COPY --from=fetch --chmod=0755 /staging/ExpansionHunter /usr/local/bin/ExpansionHunter
COPY --from=fetch --chmod=0755 /staging/ExpansionHunterDenovo /usr/local/bin/ExpansionHunterDenovo
