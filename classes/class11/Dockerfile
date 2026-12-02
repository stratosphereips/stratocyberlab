FROM python:3.14.4-slim-trixie@sha256:2ca02f32b4d9d893863367ce07ec1972819f476dd38d8612f2a9cb6a41cbb727 AS python-runtime

FROM python-runtime AS python-deps
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev \
    && rm -rf /var/lib/apt/lists/*
COPY files/slips-requirements-small.txt /tmp/slips-requirements.txt
RUN python3 -m pip install --no-cache-dir --no-deps --target /deps -r /tmp/slips-requirements.txt

FROM --platform=$BUILDPLATFORM golang:1.26.8-bookworm@sha256:dc9ad6c05acc7a88e5b71bde60a5fe3bd4b9f0db209011711b464107438a8107 AS pigeon
WORKDIR /src
ARG TARGETOS
ARG TARGETARCH
RUN git init -q \
    && git fetch -q --depth=1 https://github.com/stratosphereips/p2p4slips.git afb03288ed7b8822a3051d7ac42e9f6242e757cf \
    && git checkout -q --detach FETCH_HEAD \
    && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -p 2 -buildvcs=false -o /p2p4slips .

FROM zeek/zeek:8.0.10@sha256:73e80e9cd23ff71fd28d158e9a9af5c7b2b0ef5d4036af61521827531347c0e3 AS lab-base
USER root
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        arp-scan ca-certificates curl file git iproute2 iptables less lsof nano net-tools \
        openssh-server procps redis-server tmux tshark vim whois yara \
    && rm -rf /var/lib/apt/lists/*
COPY --from=python-runtime /usr/local/ /usr/local/
RUN ldconfig

FROM lab-base AS slips-source
COPY files/install-slips.sh /tmp/install-slips.sh
COPY slips-classroom.patch /tmp/slips-classroom.patch
RUN /tmp/install-slips.sh /tmp/slips-classroom.patch

FROM lab-base
COPY --from=slips-source /opt/slips-classroom /opt/slips-classroom
COPY --from=python-deps /deps /opt/slips-classroom/deps
COPY --from=pigeon /p2p4slips /opt/slips-classroom/src/p2p4slips/p2p4slips
COPY files/run-slips-lite.sh /opt/slips-classroom/run.sh
COPY files/activate-slips-lite.sh /opt/slips-classroom/activate.sh
COPY sshd_config /etc/ssh/sshd_config
COPY files /data

ENV TERM=xterm-256color
RUN mkdir -p /run/sshd /root/.ssh \
    && install -m 755 /data/slips /usr/local/bin/slips \
    && ln -s /opt/slips-classroom/src /StratosphereLinuxIPS \
    && echo "PS1='\[\e[92m\]\u\[\e[0m\]@\[\e[94m\]\h\[\e[0m\]:\[\e[35m\]\w\[\e[0m\]# '" >> /root/.bashrc \
    && echo "export LC_CTYPE=C.UTF-8" >> /root/.bashrc \
    && echo 'export PATH=$PATH:/usr/local/zeek/bin' >> /root/.bashrc \
    && echo "root:admin" | chpasswd

ENTRYPOINT []
CMD ["/usr/sbin/sshd", "-D"]
