import os

c = get_config()

c.JupyterHub.bind_url = "http://:8000"
c.JupyterHub.db_url = "sqlite:////data/jupyterhub.sqlite"
c.JupyterHub.cookie_secret_file = "/data/jupyterhub_cookie_secret"

# Authentication
c.JupyterHub.authenticator_class = "nativeauthenticator.NativeAuthenticator"
c.NativeAuthenticator.open_signup = False

c.Authenticator.admin_users = {"admin"}
c.Authenticator.allow_existing_users = True

# DockerSpawner
c.JupyterHub.spawner_class = "dockerspawner.DockerSpawner"

c.DockerSpawner.image = "lapiorender-user:latest"
c.DockerSpawner.network_name = "lapiorender"
c.DockerSpawner.use_internal_ip = True

# Separate persistent volume per user
c.DockerSpawner.volumes = {
    "lapiorender-{username}": "/home/jovyan/work"
}

c.DockerSpawner.notebook_dir = "/home/jovyan/work"
c.Spawner.default_url = "/lab"

# Resource limits
c.DockerSpawner.mem_limit = "1G"
c.DockerSpawner.cpu_limit = 1.0

# Container cleanup
c.DockerSpawner.remove = True
