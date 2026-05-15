# bd-gold-acquisition-maintenance

Contenedor para ejecutar tareas de mantenimiento sobre PostgreSQL desde un scheduled task en AWS.

Se separa de `bd-gold-maintenance` (que corre cada 4 horas con el resto de los esquemas) porque las vistas de `acquisition` necesitan refrescarse con mayor frecuencia.

## Seguridad

Este repositorio puede ser publico. No debes versionar credenciales reales.

- `.env` esta ignorado por Git y por Docker.
- Usa `.env.example` solo como plantilla local.

## Variables de entorno soportadas

El script acepta cualquiera de estos formatos:

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PGPASSWORD`
- `POSTGRES_HOST_GOLD`, `POSTGRES_PORT_GOLD`, `POSTGRES_DB_GOLD`, `POSTGRES_USER_GOLD`, `POSTGRES_PASSWORD_GOLD`

Opcionalmente:

- `PGSSLMODE` si tu conexion requiere SSL. Un valor comun es `require`.

## Ejecucion local

```bash
docker build -t bd-gold-acquisition-maintenance .
docker run --rm --env-file .env bd-gold-acquisition-maintenance
```

## Comportamiento

El contenedor refresca, en orden, las siguientes vistas materializadas:

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY acquisition.acquisition_funnel;
REFRESH MATERIALIZED VIEW CONCURRENTLY acquisition.deal_fronteras;
```

- `acquisition.acquisition_funnel`: consolida en una fila por entidad todas las etapas del embudo de adquisición (desde primer contacto en HubSpot hasta deal ganado).
- `acquisition.deal_fronteras`: consolida una frontera por cada deal que se puede conectar con `acquisition_funnel`.

Cron sugerido (cada hora en punto):

```
0 * * * *
```

## Variables recomendadas en el proveedor

- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_USER`
- `DB_PGPASSWORD`
- `PGSSLMODE` si aplica
