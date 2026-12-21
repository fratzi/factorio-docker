# syntax=docker/dockerfile:1
FROM ubuntu:26.04 AS rcon-builder
RUN apt-get update --error-on=any \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential
WORKDIR /src
COPY rcon/ ./
RUN make

FROM ubuntu:26.04 AS runtime
ARG PUID=845
ARG PGID=845
ARG PRESET=""
ENV PORT=34197 RCON_PORT=27015 \
    SAVES=/factorio/saves CONFIG=/factorio/config MODS=/factorio/mods \
    SCENARIOS=/factorio/scenarios SCRIPTOUTPUT=/factorio/script-output \
    PUID=$PUID PGID=$PGID PRESET=$PRESET DLC_SPACE_AGE=true \
    UPDATE_OS_ON_START=true

RUN set -eu; export DEBIAN_FRONTEND=noninteractive; \
    apt-get update --error-on=any; \
    apt-get -y --with-new-pkgs upgrade; \
    apt-get install -y --no-install-recommends ca-certificates curl jq pwgen util-linux passwd tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd -o --system --gid "$PGID" factorio; \
    useradd -o --system --uid "$PUID" --gid "$PGID" --no-create-home --shell /bin/sh factorio; \
    install -d -o factorio -g factorio /factorio; \
    mkdir -p /opt/factorio/bin/x64 /opt/factorio/config; \
    case "$(dpkg --print-architecture)" in \
        amd64) arch=x64; mirror=https://security.ubuntu.com/ubuntu ;; \
        arm64) arch=arm64; mirror=https://ports.ubuntu.com/ubuntu-ports ;; \
        *) echo "Use a native amd64 or arm64 build" >&2; exit 1 ;; \
    esac; \
    printf 'deb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] %s resolute-security main universe\n' \
        "$mirror" > /etc/apt/factorio-security.list; \
    ln -s "/factorio/headless/bin/$arch/factorio" /opt/factorio/bin/x64/factorio; \
    ln -s /factorio/headless/data /opt/factorio/data; \
    ln -s "$SAVES" /opt/factorio/saves; \
    ln -s "$SCENARIOS" /opt/factorio/scenarios

COPY --chmod=0755 files/*.sh /
COPY files/config.ini /opt/factorio/config/config.ini
COPY --from=rcon-builder /src/rcon /usr/local/bin/rcon
VOLUME /factorio
EXPOSE 34197/udp 27015/tcp
STOPSIGNAL SIGINT
HEALTHCHECK --interval=30s --timeout=10s --start-period=5m --retries=3 CMD ["/docker-healthcheck.sh"]
ENTRYPOINT ["/docker-entrypoint.sh"]

FROM runtime AS rootless
ENV UPDATE_OS_ON_START=false
RUN chown 1000:1000 /factorio
USER 1000:1000

# The default target can install security updates before dropping privileges.
FROM runtime AS regular
