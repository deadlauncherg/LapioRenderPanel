FROM quay.io/jupyter/base-notebook:latest

USER root

RUN pip install --no-cache-dir \
    jupyterlab \
    jupyter-server-proxy

RUN apt-get update && apt-get install -y \
    curl git wget nano vim procps \
    ca-certificates sudo \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /workspace \
    && chown -R jovyan:users /workspace

USER jovyan

WORKDIR /workspace

EXPOSE 7860

CMD ["start-notebook.py", \
     "--ServerApp.ip=0.0.0.0", \
     "--ServerApp.port=7860", \
     "--ServerApp.allow_remote_access=True", \
     "--ServerApp.token=${JUPYTER_TOKEN}"]
