CONTAINER ?= mockpg-postgres
POD ?= pod.yaml

.PHONY: up down logs

up:
	podman kube play --replace $(POD)
	podman logs -f $(CONTAINER)

down:
	podman kube down $(POD)

logs:
	podman logs -f $(CONTAINER)
