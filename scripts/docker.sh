#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$APP_DIR"

usage() {
  cat <<EOF
Usage: $(basename "$0") <command> [docker-compose args...]

Commands:
  build     Build the Docker image(s)
  start     Start containers in the background (builds if needed)
  stop      Stop running containers without removing them
  restart   Restart containers
  delete    Stop and remove containers, networks, volumes, and local images
  status    Show container status
  logs      Follow container logs
  help      Show this help message

Examples:
  ./scripts/docker.sh build
  ./scripts/docker.sh start
  PORT=4000 ./scripts/docker.sh start --build
  ./scripts/docker.sh stop
  ./scripts/docker.sh delete
EOF
}

print_endpoint() {
  local container_id binding host port display_host
  container_id="$(docker compose ps -q --status running app 2>/dev/null || true)"
  if [[ -z "$container_id" ]]; then
    return 0
  fi

  binding="$(docker port "$container_id" 2>/dev/null | awk '/->/ {print $3; exit}' || true)"
  if [[ -z "$binding" ]]; then
    return 0
  fi

  host="${binding%:*}"
  port="${binding##*:}"
  if [[ "$host" == "0.0.0.0" || "$host" == "[::]" || "$host" == "::" ]]; then
    display_host="localhost"
  else
    display_host="$host"
  fi

  echo "Docker is up and running:"
  echo "  Host: ${display_host} (bound: ${host})"
  echo "  Port: ${port}"
  echo "  URL:  http://${display_host}:${port}"
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

COMMAND="$1"
shift

case "$COMMAND" in
  build)
    docker compose build "$@"
    ;;
  start|up)
    has_wait=false
    for arg in "$@"; do
      if [[ "$arg" == "--wait" ]]; then
        has_wait=true
        break
      fi
    done
    if [[ "$has_wait" == true ]]; then
      docker compose up -d "$@"
    else
      docker compose up -d --wait "$@"
    fi
    print_endpoint
    ;;
  stop)
    docker compose stop "$@"
    ;;
  restart)
    docker compose restart "$@"
    print_endpoint
    ;;
  delete|rm|clean)
    docker compose down --rmi local --volumes --remove-orphans "$@"
    ;;
  status|ps)
    docker compose ps "$@"
    print_endpoint
    ;;
  logs)
    docker compose logs -f "$@"
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    echo "Unknown command: $COMMAND" >&2
    usage >&2
    exit 1
    ;;
esac
