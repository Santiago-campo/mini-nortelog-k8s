NS = mini-nortelog
CLUSTER = mini-nortelog
IMAGES = nginx:1.30.9-alpine traefik/whoami:v1.11.0 postgres:17.6-alpine adminer:5.3.0

.PHONY: cluster secret deploy test images stop start destroy

cluster:
	k3d cluster create --config k3d/cluster.yaml

secret:
	kubectl apply -f k8s/namespace.yaml
	kubectl create secret generic postgres-secret -n $(NS) --from-env-file=.env --dry-run=client -o yaml | kubectl apply -f -
	kubectl label secret postgres-secret -n $(NS) app=postgres part-of=$(NS) --overwrite

deploy:
	kubectl apply -k k8s
	kubectl wait --for=condition=Available deployment --all -n $(NS) --timeout=300s

test:
	for h in web envios adminer; do curl -fsS -o /dev/null --retry 30 --retry-delay 2 --retry-all-errors -H "Host: $$h.nortelog.localhost" http://localhost:8080 && echo "$$h OK" || exit 1; done

images:
	for i in $(IMAGES); do docker pull $$i || exit 1; done
	k3d image import $(IMAGES) -c $(CLUSTER)

stop:
	k3d cluster stop $(CLUSTER)

start:
	k3d cluster start $(CLUSTER)

destroy:
	k3d cluster delete $(CLUSTER)
