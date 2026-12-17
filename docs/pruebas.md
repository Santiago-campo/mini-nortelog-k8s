# Pruebas

## 1. Autorreparación
Borro un Pod de la web y el Deployment crea otro.
```
$ kubectl get pods -n mini-nortelog -l app=web
NAME                   READY   STATUS    RESTARTS      AGE
web-64584498f5-npjk4   1/1     Running   2 (32m ago)   15h
web-64584498f5-p6x66   1/1     Running   2 (33m ago)   15h
```
```
$ kubectl delete -n mini-nortelog $(kubectl get pods -n mini-nortelog -l app=web -o name | head -1)
pod "web-64584498f5-npjk4" deleted from mini-nortelog namespace
```
```
$ kubectl get pods -n mini-nortelog -l app=web
NAME                   READY   STATUS              RESTARTS      AGE
web-64584498f5-5q9ch   0/1     ContainerCreating   0             1s
web-64584498f5-p6x66   1/1     Running             2 (33m ago)   15h
```

## 2. Reparto de carga
```
$ for i in $(seq 6); do curl -s http://envios.nortelog.localhost:8080 | grep Hostname; done
Hostname: envios-7cbbd557dd-x4gr9
Hostname: envios-7cbbd557dd-tzc82
Hostname: envios-7cbbd557dd-mqdh7
Hostname: envios-7cbbd557dd-tzc82
Hostname: envios-7cbbd557dd-mqdh7
Hostname: envios-7cbbd557dd-x4gr9
```

## 3. Escalado
```
$ kubectl scale deploy/envios -n mini-nortelog --replicas=5
deployment.apps/envios scaled
```
```
$ kubectl rollout status deploy/envios -n mini-nortelog
Waiting for deployment "envios" rollout to finish: 3 of 5 updated replicas are available...
Waiting for deployment "envios" rollout to finish: 4 of 5 updated replicas are available...
deployment "envios" successfully rolled out
```
```
$ kubectl get pods -n mini-nortelog -l app=envios
NAME                      READY   STATUS    RESTARTS      AGE
envios-7cbbd557dd-4shnq   1/1     Running   0             43s
envios-7cbbd557dd-gwjtp   1/1     Running   0             43s
envios-7cbbd557dd-mqdh7   1/1     Running   1 (33m ago)   14h
envios-7cbbd557dd-tzc82   1/1     Running   2 (33m ago)   15h
envios-7cbbd557dd-x4gr9   1/1     Running   2 (33m ago)   15h
```
```
$ kubectl scale deploy/envios -n mini-nortelog --replicas=2
deployment.apps/envios scaled
```
```
$ kubectl rollout status deploy/envios -n mini-nortelog
deployment "envios" successfully rolled out
```
```
$ kubectl get pods -n mini-nortelog -l app=envios
NAME                      READY   STATUS    RESTARTS      AGE
envios-7cbbd557dd-tzc82   1/1     Running   2 (34m ago)   15h
envios-7cbbd557dd-x4gr9   1/1     Running   2 (34m ago)   15h
```

## 4. Actualización y vuelta atrás
```
$ kubectl set image deploy/envios -n mini-nortelog envios=traefik/whoami:v1.10.4
deployment.apps/envios image updated
```
```
$ kubectl rollout status deploy/envios -n mini-nortelog
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
deployment "envios" successfully rolled out
```
```
$ kubectl rollout undo deploy/envios -n mini-nortelog
deployment.apps/envios rolled back
```
```
$ kubectl rollout status deploy/envios -n mini-nortelog
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
Waiting for deployment "envios" rollout to finish: 1 old replicas are pending termination...
deployment "envios" successfully rolled out
```

## 5. Caída de un nodo
```
$ kubectl get pods -n mini-nortelog -o wide
NAME                        READY   STATUS    RESTARTS      AGE    IP           NODE                         NOMINATED NODE   READINESS GATES
adminer-68b9459794-zlltr    1/1     Running   2 (34m ago)   15h    10.42.0.28   k3d-mini-nortelog-agent-0    <none>           <none>
envios-7cbbd557dd-9n778     1/1     Running   0             8s     10.42.1.13   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-fxmww     1/1     Running   0             6s     10.42.2.24   k3d-mini-nortelog-agent-1    <none>           <none>
envios-7cbbd557dd-wqcp2     1/1     Running   0             2s     10.42.0.30   k3d-mini-nortelog-agent-0    <none>           <none>
postgres-56c56cd647-mpnfr   1/1     Running   2 (34m ago)   15h    10.42.0.26   k3d-mini-nortelog-agent-0    <none>           <none>
web-64584498f5-5q9ch        1/1     Running   0             108s   10.42.1.9    k3d-mini-nortelog-server-0   <none>           <none>
web-64584498f5-p6x66        1/1     Running   2 (34m ago)   15h    10.42.2.20   k3d-mini-nortelog-agent-1    <none>           <none>
```
```
$ date +%T; k3d node stop k3d-mini-nortelog-agent-1
09:04:43
```
```
$ date +%T; kubectl get nodes; kubectl get pods -n mini-nortelog -o wide
09:05:43
NAME                         STATUS     ROLES           AGE   VERSION
k3d-mini-nortelog-agent-0    Ready      <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-agent-1    NotReady   <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-server-0   Ready      control-plane   15h   v1.35.10+k3s1
NAME                        READY   STATUS    RESTARTS      AGE    IP           NODE                         NOMINATED NODE   READINESS GATES
adminer-68b9459794-zlltr    1/1     Running   2 (36m ago)   15h    10.42.0.28   k3d-mini-nortelog-agent-0    <none>           <none>
envios-7cbbd557dd-9n778     1/1     Running   0             83s    10.42.1.13   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-fxmww     1/1     Running   0             81s    10.42.2.24   k3d-mini-nortelog-agent-1    <none>           <none>
envios-7cbbd557dd-wqcp2     1/1     Running   0             77s    10.42.0.30   k3d-mini-nortelog-agent-0    <none>           <none>
postgres-56c56cd647-mpnfr   1/1     Running   2 (36m ago)   15h    10.42.0.26   k3d-mini-nortelog-agent-0    <none>           <none>
web-64584498f5-5q9ch        1/1     Running   0             3m3s   10.42.1.9    k3d-mini-nortelog-server-0   <none>           <none>
web-64584498f5-p6x66        1/1     Running   2 (36m ago)   15h    10.42.2.20   k3d-mini-nortelog-agent-1    <none>           <none>
```
```
$ date +%T; kubectl get nodes; kubectl get pods -n mini-nortelog -o wide
09:11:43
NAME                         STATUS     ROLES           AGE   VERSION
k3d-mini-nortelog-agent-0    Ready      <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-agent-1    NotReady   <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-server-0   Ready      control-plane   15h   v1.35.10+k3s1
NAME                        READY   STATUS        RESTARTS      AGE     IP           NODE                         NOMINATED NODE   READINESS GATES
adminer-68b9459794-zlltr    1/1     Running       2 (42m ago)   15h     10.42.0.28   k3d-mini-nortelog-agent-0    <none>           <none>
envios-7cbbd557dd-9n778     1/1     Running       0             7m23s   10.42.1.13   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-f7v5h     1/1     Running       0             74s     10.42.1.14   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-fxmww     1/1     Terminating   0             7m21s   10.42.2.24   k3d-mini-nortelog-agent-1    <none>           <none>
envios-7cbbd557dd-wqcp2     1/1     Running       0             7m17s   10.42.0.30   k3d-mini-nortelog-agent-0    <none>           <none>
postgres-56c56cd647-mpnfr   1/1     Running       2 (42m ago)   15h     10.42.0.26   k3d-mini-nortelog-agent-0    <none>           <none>
web-64584498f5-5q9ch        1/1     Running       0             9m3s    10.42.1.9    k3d-mini-nortelog-server-0   <none>           <none>
web-64584498f5-8wlrh        1/1     Running       0             74s     10.42.0.31   k3d-mini-nortelog-agent-0    <none>           <none>
web-64584498f5-p6x66        1/1     Terminating   2 (42m ago)   15h     10.42.2.20   k3d-mini-nortelog-agent-1    <none>           <none>
```
```
$ date +%T; k3d node start k3d-mini-nortelog-agent-1
09:11:43
INFO[0000] Starting node 'k3d-mini-nortelog-agent-1'    
```
```
$ kubectl get nodes; kubectl get pods -n mini-nortelog -o wide
NAME                         STATUS   ROLES           AGE   VERSION
k3d-mini-nortelog-agent-0    Ready    <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-agent-1    Ready    <none>          15h   v1.35.10+k3s1
k3d-mini-nortelog-server-0   Ready    control-plane   15h   v1.35.10+k3s1
NAME                        READY   STATUS    RESTARTS      AGE     IP           NODE                         NOMINATED NODE   READINESS GATES
adminer-68b9459794-zlltr    1/1     Running   2 (43m ago)   15h     10.42.0.28   k3d-mini-nortelog-agent-0    <none>           <none>
envios-7cbbd557dd-9n778     1/1     Running   0             8m24s   10.42.1.13   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-f7v5h     1/1     Running   0             2m15s   10.42.1.14   k3d-mini-nortelog-server-0   <none>           <none>
envios-7cbbd557dd-wqcp2     1/1     Running   0             8m18s   10.42.0.30   k3d-mini-nortelog-agent-0    <none>           <none>
postgres-56c56cd647-mpnfr   1/1     Running   2 (43m ago)   15h     10.42.0.26   k3d-mini-nortelog-agent-0    <none>           <none>
web-64584498f5-5q9ch        1/1     Running   0             10m     10.42.1.9    k3d-mini-nortelog-server-0   <none>           <none>
web-64584498f5-8wlrh        1/1     Running   0             2m15s   10.42.0.31   k3d-mini-nortelog-agent-0    <none>           <none>
```
```
$ cat /tmp/bucle.txt
09:04:28  web=200  envios=200  adminer=200
09:04:33  web=200  envios=200  adminer=200
09:04:38  web=200  envios=200  adminer=200
09:04:43  web=000  envios=000  adminer=000
09:04:54  web=000  envios=000  adminer=000
09:04:59  web=000  envios=000  adminer=000
09:05:09  web=000  envios=000  adminer=000
09:05:14  web=000  envios=000  adminer=000
09:05:24  web=000  envios=000  adminer=000
09:05:29  web=000  envios=000  adminer=000
09:05:39  web=000  envios=000  adminer=000
09:05:44  web=000  envios=000  adminer=000
09:05:54  web=000  envios=000  adminer=000
09:05:59  web=000  envios=000  adminer=000
09:06:09  web=000  envios=000  adminer=000
09:06:14  web=000  envios=000  adminer=000
09:06:24  web=000  envios=000  adminer=000
09:06:29  web=000  envios=000  adminer=000
09:06:40  web=000  envios=000  adminer=000
09:06:45  web=000  envios=000  adminer=000
09:06:55  web=000  envios=000  adminer=000
09:07:00  web=000  envios=000  adminer=000
09:07:10  web=000  envios=000  adminer=000
09:07:15  web=000  envios=000  adminer=000
09:07:25  web=000  envios=000  adminer=000
09:07:30  web=000  envios=000  adminer=000
09:07:40  web=000  envios=000  adminer=000
09:07:45  web=000  envios=000  adminer=000
09:07:55  web=000  envios=000  adminer=000
09:08:00  web=000  envios=000  adminer=000
09:08:10  web=000  envios=000  adminer=000
09:08:16  web=000  envios=000  adminer=000
09:08:26  web=000  envios=000  adminer=000
09:08:31  web=000  envios=000  adminer=000
09:08:41  web=000  envios=000  adminer=000
09:08:46  web=000  envios=000  adminer=000
09:08:56  web=000  envios=000  adminer=000
09:09:01  web=000  envios=000  adminer=000
09:09:11  web=000  envios=000  adminer=000
09:09:16  web=000  envios=000  adminer=000
09:09:26  web=000  envios=000  adminer=000
09:09:31  web=000  envios=000  adminer=000
09:09:41  web=000  envios=000  adminer=000
09:09:46  web=000  envios=000  adminer=000
09:09:56  web=000  envios=000  adminer=000
09:10:02  web=000  envios=000  adminer=000
09:10:12  web=000  envios=000  adminer=000
09:10:17  web=000  envios=000  adminer=000
09:10:27  web=000  envios=000  adminer=000
09:10:32  web=000  envios=000  adminer=000
09:10:42  web=000  envios=000  adminer=000
09:10:47  web=000  envios=000  adminer=000
09:10:57  web=000  envios=000  adminer=000
09:11:02  web=000  envios=000  adminer=000
09:11:12  web=000  envios=000  adminer=000
09:11:17  web=000  envios=000  adminer=000
09:11:27  web=000  envios=000  adminer=000
09:11:32  web=200  envios=200  adminer=200
09:11:39  web=200  envios=200  adminer=200
09:11:44  web=200  envios=200  adminer=200
09:11:50  web=200  envios=200  adminer=200
09:11:55  web=200  envios=200  adminer=200
09:12:00  web=200  envios=200  adminer=200
09:12:05  web=200  envios=200  adminer=200
09:12:10  web=200  envios=200  adminer=200
09:12:15  web=200  envios=200  adminer=200
09:12:20  web=200  envios=200  adminer=200
09:12:25  web=200  envios=200  adminer=200
09:12:30  web=200  envios=200  adminer=200
09:12:35  web=200  envios=200  adminer=200
09:12:40  web=200  envios=200  adminer=200
```

### Conclusión

- Al parar agent-1 (09:04:43), las tres URLs dejaron de responder.
- El nodo aparecía como NotReady un minuto después.
- Unos 5 o 6 minutos después, Kubernetes recreó en otros nodos los Pods afectados de web y envíos, además de Traefik y CoreDNS.
- El servicio volvió solo a las 09:11:32 (6 min 49 s), antes de arrancar el nodo.
- PostgreSQL y Adminer estaban en agent-0 y sus Pods no se vieron afectados.
- Causa del corte total: Traefik tenía una sola réplica y estaba en agent-1. CoreDNS también estaba allí. Se deduce porque ambos se recrearon durante la caída.
- Mejora posible: más réplicas de Traefik y CoreDNS, repartidas entre nodos.

## 6. Persistencia
Tabla envios con 3 filas (Madrid, Bilbao, Vigo).

| Caso | Resultado | Explicación |
|---|---|---|
| a) Borrar el Pod | 3 filas | El Pod nuevo monta el mismo PVC |
| b) make stop y make start | 3 filas | Los contenedores se detienen, no se borran |
| c) make destroy y crear de nuevo | La tabla no existe | local-path guarda los datos dentro del contenedor del nodo, que se elimina |

Salida de a) y b):

    1 | Madrid
    2 | Bilbao
    3 | Vigo
    (3 rows)

Salida de c):

    ERROR:  relation "envios" does not exist

En c) se ejecuta también make secret, porque un clúster nuevo no tiene el Secret.

Comandos usados:

    # crear la tabla
    CREATE TABLE envios (id serial PRIMARY KEY, destino text);
    INSERT INTO envios (destino) VALUES ('Madrid'), ('Bilbao'), ('Vigo');
    # a)
    kubectl delete pod -n mini-nortelog -l app=postgres
    # b)
    make stop && make start
    # c)
    make destroy && make cluster secret deploy
    # comprobación en los tres casos
    SELECT * FROM envios;

## 7. Reconstrucción total
`time make cluster secret deploy test` desde un clúster borrado, con las tres URLs en OK:

    real    1m1,870s
