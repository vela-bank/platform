# `platform`

Plataforma de desarrollo local de [Vela Bank](https://github.com/vela-bank).

Es el entorno bancario completo en una máquina de desarrollo: sin credenciales reales, sin datos
reales y sin costos de nube. Provee las dependencias locales y el clúster `kind` con Argo CD para
correr `core-banking-service`, `transfers-service` y `web`. No es producción: la infraestructura
real vive en `infra` y `gitops`.

La guía completa de uso está en
[Desarrollo local](https://github.com/vela-bank/docs/blob/main/docs/operations/local-development.md).

## Qué contiene

| Ruta | Contenido |
| --- | --- |
| `compose/` | PostgreSQL core y transfers, Redis, Keycloak y observabilidad. |
| `kind/` | Namespaces y configuración del clúster local. |
| `scripts/` | Bootstrap de Floci, Argo CD, clonado de repos y datos sintéticos. |

## Prerrequisitos

- Docker o Podman con Docker Compose.
- `make`.
- `kubectl`, `kind` y `helm`.
- `gh` y Argo CD CLI.
- Floci CLI (emulación de AWS).

Detalle y versiones en
[Desarrollo local §2](https://github.com/vela-bank/docs/blob/main/docs/operations/local-development.md#2-prerrequisitos).

## Comandos

```bash
make dev-up            # levanta PostgreSQL, Redis y Keycloak
make dev-down          # baja las dependencias locales
make dev-reset         # borra volúmenes y recrea las dependencias
make kind-up           # crea el clúster kind `vela-bank`
make argocd-bootstrap  # instala Argo CD en el clúster
```

Los targets usan `compose/compose.yml` y `scripts/argocd-bootstrap.sh`; si el archivo todavía no
existe, el comando avisa y sale sin cambiar nada.

## Configuración

Copiar `.env.example` a `.env` y completar solo con valores locales descartables:

```bash
cp .env.example .env
```

`.env` nunca se versiona. Las variables y sus usos están en
[Desarrollo local §8](https://github.com/vela-bank/docs/blob/main/docs/operations/local-development.md#8-variables-de-entorno).

## Estado

- [x] A1 — esqueleto y comandos base.
- [x] A2 — `compose/compose.yml` (PostgreSQL core/transfers/Keycloak, Redis) y realm de Keycloak.
- [ ] A3 — Floci, `kind/` y bootstrap de Argo CD.
- [ ] A4 — Observabilidad, `clone-all.sh` y seed sintético (credenciales de usuarios y secreto del
  cliente `transfers-service` desde `.env`).

Notas de Keycloak: `sslRequired: none` y realm importado al arrancar (`start-dev --import-realm`).
El realm no contiene contraseñas ni secretos: los usuarios existen sin credenciales hasta el seed
de A4, y Keycloak genera el secreto del cliente confidencial `transfers-service` al importar.

## Documentación relacionada

- [Mapa de repositorios](https://github.com/vela-bank/docs/blob/main/docs/architecture/repo-map.md)
- [Desarrollo local](https://github.com/vela-bank/docs/blob/main/docs/operations/local-development.md)
- [ADR-0011 — Plataforma y operaciones](https://github.com/vela-bank/docs/blob/main/docs/adr/0011-platform-and-operations.md)
- [ADR-0012 — Ciclo de vida de datos locales](https://github.com/vela-bank/docs/blob/main/docs/adr/0012-local-data-lifecycle.md)
- [Plan de acción](https://github.com/vela-bank/docs/blob/main/docs/action-plan.md)

## Licencia

Apache-2.0. Ver [`LICENSE`](LICENSE).
