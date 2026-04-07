# DB - AI Schedule Generator (P2)

Esta carpeta contiene la parte de base de datos del proyecto (PostgreSQL).  
Incluye: esquema, datos de ejemplo y consultas base para recuperación (RAG) y soporte al motor de horarios.

---

## Archivos

- `schema.sql`: crea las tablas del contrato.
- `seed.sql`: carga datos de demo (2 carreras, cursos, prerequisitos y secciones).
- `queries.sql`: consultas para probar y para que n8n/Python recuperen información.
- `docker-compose.yml`: levanta Postgres en Docker (para correr local).

---

## Convención para tipos de cursos (sin cambiar el contrato)

No se agregan columnas nuevas. El tipo se guarda en `courses.description`:

- Obligatorias: `TYPE:CORE;`
- Electivas: `TYPE:ELECTIVE;`
- Énfasis: `TYPE:EMPHASIS; TRACK:<NOMBRE>;`  
  Ejemplo: `TYPE:EMPHASIS; TRACK:DATA;`

---

## Levantar Postgres con Docker (local)

1) Abrir Docker Desktop (solo para levantar la base).
2) Desde la raíz del repo ejecutar:

```bash
docker compose -f db/docker-compose.yml up -d
```

### Conexión por defecto (según el compose)

- Host: `localhost`
- Port: `5433`
- Database: `schedule_db`
- User: `postgres`
- Password: `postgres`

> Si tu máquina no tiene conflicto de puertos, puedes usar `5432`, pero en este repositorio está configurado `5433` para evitar choques.

---

## Ejecutar (orden recomendado)

Desde tu cliente SQL (DataGrip / pgAdmin / DBeaver / psql):

1) Correr `schema.sql`
2) Correr `seed.sql`
3) (Opcional) Correr `queries.sql` para validar

---

## Validación rápida (queries)

Después de correr el `seed.sql`, puedes validar con:

```sql
SELECT COUNT(*) AS careers FROM careers;
SELECT COUNT(*) AS courses FROM courses;
SELECT COUNT(*) AS prereqs FROM course_prerequisites;
SELECT COUNT(*) AS sections FROM course_sections;
```

---

## Apagar la base (para no gastar recursos)

Cuando termines:

```bash
docker compose -f db/docker-compose.yml down
```

---

## Ajuste rápido (importante)

Revisa estas 2 cosas antes de correr todo:

1) **Puerto**: si te conectaste por `5433`, déjalo así.
2) **Nombres**: `schedule_db` y `postgres/postgres` deben coincidir con tu `docker-compose.yml`.

---


