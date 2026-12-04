# Entrega final de DealHunter

## Esquema de la base de datos de DealHunter

DealHunter usa PostgreSQL en Supabase. El diagrama muestra las claves y las
relaciones principales. El esquema completo está en
[`supabase/schema.sql`](../supabase/schema.sql).

```mermaid
erDiagram
    AUTH_USERS ||--o| PROFILES : tiene
    PROFILES ||--o{ DEALS : publica
    STORES ||--o{ DEALS : ofrece
    CATEGORIES ||--o{ DEALS : agrupa

    AUTH_USERS {
        uuid id PK
    }
    PROFILES {
        uuid id PK, FK
        text username
        text role
    }
    STORES {
        uuid id PK
        text name UK
        text type
    }
    CATEGORIES {
        uuid id PK
        text name UK
        text icon
    }
    DEALS {
        uuid id PK
        text title
        numeric original_price
        numeric deal_price
        timestamptz expires_at
        text status
        uuid store_id FK
        uuid category_id FK
        uuid user_id FK
    }
```

### Relaciones

- `AUTH_USERS` representa `auth.users`, la tabla administrada por Supabase Auth.
  Al crear un usuario, el trigger `on_auth_user_created` genera su perfil con
  el mismo ID.
- Cada oferta pertenece a un perfil, una tienda y una categoría. Un perfil,
  una tienda o una categoría pueden existir sin ofertas asociadas.
- El precio de oferta debe ser menor que el precio original.

#### Operaciones y permisos

| Tabla | Operación y motivo |
| --- | --- |
| `profiles` | Identifica a los usuarios y guarda su rol. Cada usuario autenticado puede actualizar su propio perfil. |
| `stores` y `categories` | Son catálogos de solo lectura en la app. El equipo mantiene sus datos en Supabase y el nombre único evita duplicados. |
| `deals` | Guarda las ofertas. Las políticas RLS permiten la lectura a usuarios autenticados y limitan la actualización y eliminación directas al propietario. |