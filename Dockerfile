FROM postgres:18-bookworm AS builder
LABEL org.opencontainers.image.source="https://github.com/migu/cnpg-extension-vchord"
LABEL org.opencontainers.image.description="VectorChord extension for CloudNativePG"
LABEL org.opencontainers.image.licenses="AGPL-3.0"

RUN apt-get update && \
    apt-get install -y \
        build-essential \
        git \
        curl \
        postgresql-server-dev-18 \
        cmake
RUN curl https://sh.rustup.rs -sSf | sh -s -- -y
RUN git clone --branch 1.1.1 --depth 1 https://github.com/tensorchord/VectorChord.git /src

WORKDIR /src
ENV PATH="/root/.cargo/bin:${PATH}"
RUN git switch -c 1.1.1
RUN make \
 && make install DESTDIR=/out

FROM scratch

COPY --from=builder /out/usr/lib/postgresql/18/lib/ /lib/
COPY --from=builder /out/usr/share/postgresql/18/extension/ /share/extension/

