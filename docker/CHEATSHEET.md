# Docker cheat sheet

These are Docker’s native commands. Learn images, containers, volumes, and
networks before adding aliases.

## Windows and WSL setup

Docker Desktop is optional. Install it explicitly with
`ps/bootstrap.ps1 -IncludeDockerDesktop` or:

```powershell
winget install --id Docker.DockerDesktop --exact --source winget
```

In Docker Desktop, use the WSL 2 engine and enable integration for the desired
distribution. Docker Desktop supplies the daemon; do not also install and run a
second Docker Engine inside that WSL distribution unless you deliberately want
two separate daemons. Official Windows setup:
<https://docs.docker.com/desktop/setup/install/windows-install/>.

If `docker version` already reports both a Linux client and server inside WSL,
you do not need Docker Desktop for command-line Docker work.

The bootstrap checks the default WSL distribution before installing Docker
Desktop. If a WSL `docker` command exists, it refuses the Desktop installation
unless you deliberately supply `-AllowDockerDesktopWithWslDocker`. The
additional `-AcceptDockerDesktopInstall` switch is intended only for unattended
automation after that architecture choice has been made.

Verify command, client/server, context, and Compose:

```bash
docker version
docker info
docker context ls
docker compose version
docker run --rm hello-world
```

## Images and containers

```bash
docker image ls
docker pull nginx:alpine
docker build --tag myapp:dev .
docker container ls
docker container ls --all
docker run --name web --detach --publish 8080:80 nginx:alpine
docker logs --follow web
docker exec --interactive --tty web sh
docker inspect web
docker stats
docker stop web
docker start web
docker rm web                    # must be stopped; add --force deliberately
docker image rm nginx:alpine
```

Prefer `--rm` for disposable containers and explicit image tags over `latest`.

## Storage and networking

```bash
docker volume ls
docker volume create appdata
docker run --rm --volume appdata:/data alpine ls -la /data
docker network ls
docker network inspect bridge
docker port web
```

Volumes can contain databases and other irreplaceable data. Inspect before
removing them.

## Compose

Run these in a directory containing `compose.yaml`:

```bash
docker compose config           # validate and show resolved configuration
docker compose pull
docker compose build
docker compose up --detach
docker compose ps
docker compose logs --follow
docker compose exec SERVICE sh
docker compose down             # keeps named volumes
docker compose down --volumes   # destructive: removes declared volumes
```

## Disk cleanup

Inspect first:

```bash
docker system df --verbose
docker container prune          # stopped containers; asks for confirmation
docker image prune              # dangling images
docker builder prune            # build cache
docker system prune             # combined unused data; review prompt
```

`docker system prune --all --volumes` is intentionally not automated here: it
can remove reusable images and unused volumes. Read Docker’s official prune
guide before using it: <https://docs.docker.com/engine/manage-resources/pruning/>.
