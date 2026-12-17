# Trabajo-kubernetes-
Trabajo acerca del despliegue de kubernetes local con k3d, traefik y PostgreSQL
# Mini NorteLog en Kubernetes con k3d

Despliegue local de los servicios de NorteLog (empresa ficticia) en un clúster k3d.

[![CI](https://github.com/Santiago-campo/mini-nortelog-k8s/actions/workflows/ci.yml/badge.svg)](https://github.com/Santiago-campo/mini-nortelog-k8s/actions/workflows/ci.yml)

> Local Kubernetes lab running on k3d (1 server, 2 agents).
> Corporate website, tracking service, PostgreSQL and Adminer behind Traefik.
> Fully declarative, managed with a Makefile and tested with GitHub Actions.

## Arquitectura

### Exterior

```mermaid
flowchart LR
  N[Navegador] -->|:8080| LB
  subgraph Equipo[Equipo con Ubuntu y Docker]
    subgraph k3d
      LB[loadbalancer] --> S[server-0]
      LB --> A0[agent-0]
      LB --> A1[agent-1]
    end
  end
```

Nota: el enunciado plantea Windows con WSL2; este proyecto se ha probado en Ubuntu nativo.

### Interior del clúster

```mermaid
flowchart LR
  I[Ingress Traefik] --> SW[Service web] --> W[Deployment web: 2 Pods]
  I --> SE[Service envios] --> E[Deployment envios: 3 Pods]
  I --> SA[Service adminer] --> A[Deployment adminer: 1 Pod]
  A --> SP[Service postgres] --> P[Deployment postgres: 1 Pod]
  CM[(ConfigMap web-html)] --> W
  SEC[(Secret postgres-secret)] --> P
  P --> PVC[(PVC 1 GiB)]
```

## Tecnologías

| Herramienta | Para qué se usa |
|---|---|
| Docker | Ejecuta los nodos como contenedores |
| k3d / K3s | Clúster de Kubernetes local |
| Traefik | Ingress: dirige cada host a su Service |
| nginx | Web corporativa |
| traefik/whoami | Simula el seguimiento de envíos |
| PostgreSQL | Base de datos |
| Adminer | Administración de la base de datos |
| GitHub Actions | Validación y despliegue de prueba |

## Requisitos previos

Probado con Docker 29.4.1, k3d 5.9.0 y kubectl 1.35.10, además de `make` y `curl`.

Probado en Ubuntu nativo (no en WSL2). El clúster consume aproximadamente 1,3 GiB de RAM.

## Cómo levantarlo

```bash
git clone https://github.com/Santiago-campo/mini-nortelog-k8s.git
cd mini-nortelog-k8s
cp .env.example .env
make cluster secret deploy test
```

- http://web.nortelog.localhost:8080
- http://envios.nortelog.localhost:8080
- http://adminer.nortelog.localhost:8080

Otras órdenes: `make images`, `make stop`, `make start`, `make destroy`.

## Estructura del repositorio

```
k3d/        definición del clúster
k8s/        manifiestos (kustomize)
docs/       pruebas y ADR
runbooks/   procedimientos
.github/    pipeline
Makefile    ciclo de vida
```

## Pruebas realizadas

Autorreparación, reparto de carga, escalado, actualización y vuelta atrás, caída de un nodo, persistencia y reconstrucción total (1 min 2 s). Detalle en [docs/pruebas.md](docs/pruebas.md).

## Limitaciones

- k3d: todos los nodos están en un solo equipo.
- Un único server: no hay alta disponibilidad del plano de control.
- local-path: el volumen está ligado a un nodo y se borra con el clúster.
- PostgreSQL con una sola réplica y sin copias de seguridad.
- HTTP sin TLS.

## Lo que he aprendido

He aprendido a desplegar varios servicios en Kubernetes de forma declarativa y a automatizarlo con un Makefile y GitHub Actions. La prueba de caída de un nodo me enseñó que tener réplicas de la aplicación no basta si el Ingress solo tiene una. También he visto que los datos de local-path se pierden al destruir el clúster. Mejoraría añadiendo réplicas de Traefik y copias de seguridad de PostgreSQL.

## Autor y licencia

Santiago Campo. Licencia MIT. Proyecto formativo de 2º ASIR con una empresa ficticia.
