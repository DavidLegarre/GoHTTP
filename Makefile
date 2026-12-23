CONTAINER ?= mocksql

.PHONY: up down logs

up:
	./scripts/podman-up.sh

down:
	podman rm -f $(CONTAINER)

logs:
	podman logs -f $(CONTAINER)
