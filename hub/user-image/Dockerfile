FROM quay.io/jupyter/base-notebook:latest

USER root

RUN pip install --no-cache-dir jupyterhub

RUN apt-get update && apt-get install -y \
    curl \
    git \
    wget \
    nano \
    vim \
    procps \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY install-freeroot.sh /usr/local/bin/install-freeroot
COPY install-sshx.sh /usr/local/bin/install-sshx

RUN chmod +x /usr/local/bin/install-freeroot \
    /usr/local/bin/install-sshx

RUN mkdir -p /home/jovyan/work \
    && chown -R jovyan:users /home/jovyan

USER jovyan

WORKDIR /home/jovyan/work

CMD ["jupyterhub-singleuser"]
