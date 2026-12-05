# Presentación escrita de DealHunter

## 1. Proyecto

- Repositorio: https://github.com/MichellxSalazar/dealhunter
- APK: https://uleam-my.sharepoint.com/:f:/r/personal/e0930535604_live_uleam_edu_ec/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fe0930535604%5Flive%5Fuleam%5Fedu%5Fec%2FDocuments%2FDealHunters&share=cgqHvou0NWIiQr0ZJSavkAd%2DEgUDEcFg1Ox1KZS0O65CKpGzeQhttps://uleam-my.sharepoint.com/:f:/r/personal/e0930535604_live_uleam_edu_ec/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fe0930535604%5Flive%5Fuleam%5Fedu%5Fec%2FDocuments%2FDealHunters&share=cgqHvou0NWIiQr0ZJSavkAd%2DEgUDEcFg1Ox1KZS0O65CKpGzeQ
- Problema que resuelve: en redes sociales circulan ofertas falsas o ya vencidas, y es difícil saber cuáles siguen vigentes. DealHunter reúne ofertas por tienda y categoría, muestra solo las activas y permite reportar las que ya vencieron.
- Usuario objetivo: personas que buscan promociones (consumidores) y personas que quieren compartir ofertas confiables (cazadores).
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado remoto de ofertas](capturas/ListaOfertas.png)

Listado de ofertas activas leídas desde Supabase, con búsqueda, filtros por tienda y categoría, y orden por recientes, descuento o precio.

![Detalle de una oferta](capturas/DetalleOferta.png)

Detalle de una oferta abierta por la ruta `/deals/:dealId`, con enlace copiable y botón para reportarla como vencida.

![Formulario y validación](capturas/Formulario.png)

Formulario de publicación con mensajes de validación (por ejemplo, precio de oferta mayor o igual al original).

![Error de conexión](capturas/ErrorConexión.png)

Error de conexión con el botón **Reintentar**, que recupera la lista sin reiniciar la app.

## 3. Cómo funciona

- Arquitectura: View → ViewModel → (UseCase) → Repository → RemoteService → Supabase. Detalle por carpetas en el [README](../README.md).
- Servicio y operaciones: Supabase (Auth y PostgreSQL). `GET` de tiendas, categorías y ofertas; `POST` de ofertas; `PATCH` y `DELETE` solo sobre ofertas propias; `report_expired` (función RPC) para marcar una oferta como vencida.
- Sesión: Supabase Auth con el token guardado en `flutter_secure_storage`; el cierre de sesión limpia el almacenamiento. `shared_preferences` guarda solo el tema.
- Flujo comprobado: registro, inicio de sesión, listado, detalle, publicar una oferta y verla al reconsultar, reportar vencida, tiendas y categorías, y error de red con Reintentar.
- Pruebas: `flutter analyze` sin problemas y `flutter test` con todas las pruebas aprobadas.
- Limitaciones conocidas:
  - El rol se elige al registrarse y solo se hace cumplir en la app; la política de inserción de `deals` no revisa el rol.
  - `report_expired` puede ser invocada por cualquier usuario autenticado.
  - No hay caché local: sin conexión no se muestran datos.

## 4. Esquema de la base de datos

DealHunter usa PostgreSQL en Supabase. El esquema completo está en [`supabase/schema.sql`](../supabase/schema.sql).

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

- `AUTH_USERS` representa `auth.users`, la tabla administrada por Supabase Auth. Al crear un usuario, el trigger `on_auth_user_created` genera su perfil con el mismo ID.
- Cada oferta pertenece a un perfil, una tienda y una categoría. Un perfil, una tienda o una categoría pueden existir sin ofertas.
- El precio de oferta debe ser menor que el precio original.

### Operaciones y permisos

| Tabla | Operación y motivo |
| --- | --- |
| `profiles` | Identifica a los usuarios y guarda su rol. Cada usuario autenticado puede actualizar su propio perfil. |
| `stores` y `categories` | Catálogos de solo lectura en la app. El equipo mantiene sus datos en Supabase y el nombre único evita duplicados. |
| `deals` | Guarda las ofertas. Las políticas RLS permiten la lectura a usuarios autenticados y limitan la actualización y eliminación directas al propietario. |