# RB-01: despliegue desde cero

**Objetivo:** levantar el entorno completo.
**Requisitos:** Docker en marcha, k3d, kubectl, make, curl y el puerto 8080 libre.

1. Clonar el repositorio y entrar en él.
2. `cp .env.example .env` y cambiar la contraseña.
3. `make cluster secret deploy test`
4. Verificar que salen `web OK`, `envios OK` y `adminer OK`.

## Problemas conocidos
- **Puerto 8080 ocupado:** localizar el contenedor con `docker ps` y pararlo.
- **`Empty reply from server` al principio:** Traefik está arrancando; `make test` reintenta.
- **Pod que no arranca:** `kubectl get pods -n mini-nortelog` y `kubectl describe pod <nombre> -n mini-nortelog`.

## Vuelta atrás
`make destroy` borra el clúster **y los datos**.
