FROM node:22-bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    python3 \
    python3-venv \
    python3-pip \
    curl \
    git \
    wget \
    nano \
    vim \
    procps \
    ca-certificates \
    sudo \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash jovyan

RUN python3 -m venv /opt/jupyter-venv

RUN /opt/jupyter-venv/bin/pip install --no-cache-dir \
    jupyterlab

ENV PATH="/opt/jupyter-venv/bin:$PATH"

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev

COPY . .

RUN chmod +x /app/start.sh \
    /app/installers/install-freeroot.sh \
    /app/installers/install-sshx.sh \
    && ln -s /app/installers/install-freeroot.sh /usr/local/bin/install-freeroot \
    && ln -s /app/installers/install-sshx.sh /usr/local/bin/install-sshx

RUN mkdir -p /data/workspace \
    && chown -R jovyan:jovyan /data /app

ENV HOME=/home/jovyan
ENV WORKSPACE=/data/workspace

EXPOSE 10000

USER jovyan

CMD ["/app/start.sh"]
