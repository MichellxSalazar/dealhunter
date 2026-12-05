# DealHunter

DealHunter es una aplicación Flutter para **encontrar y compartir ofertas reales** de tiendas físicas y digitales. Resuelve el problema de las ofertas falsas o vencidas que circulan en redes sociales: los usuarios consultan solo ofertas activas y pueden reportar las que ya vencieron.

**Usuarios:** *consumidores*, que buscan promociones, y *cazadores*, que publican y mantienen sus propias ofertas.

## Funcionalidades

- Registro, inicio de sesión y cierre de sesión con Supabase Auth. La sesión se restaura al abrir la app.
- Listado de ofertas activas con búsqueda, filtro por tienda y categoría, y orden por recientes, descuento o precio.
- Detalle de oferta con enlace copiable y botón **Reportar como vencida**.
- Publicar, editar y eliminar las propias ofertas (rol cazador).
- Catálogos de **Tiendas** y **Categorías** (solo lectura) con contador de ofertas; al tocar uno se filtra el listado.
- Perfil con las ofertas del usuario, cierre de sesión y tema claro, oscuro o del sistema.
- Cuatro estados en cada pantalla de datos: carga, datos, vacío y error con botón **Reintentar**.

## Requisitos

- Flutter SDK (Dart ^3.13).
- Android SDK y un emulador o un teléfono Android.
- Un proyecto Supabase con `supabase/schema.sql` y `supabase/seed.sql` ya ejecutados.

## Instalación y ejecución

Desde la raíz del repositorio:

```powershell
flutter pub get
flutter run --dart-define=SUPABASE_URL=TU_URL --dart-define=SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA
```

- `SUPABASE_URL`: dirección del proyecto, termina en `.supabase.co`.
- `SUPABASE_ANON_KEY`: clave pública (*publishable*), empieza con `sb_publishable_`.
- Los valores se piden al equipo por privado. **No se guardan en el repositorio** y nunca se debe usar la clave secreta (`service_role`) en la app.

APK de entrega:

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=TU_URL --dart-define=SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Arquitectura

Organización por funcionalidades, con capas y MVVM:

```
View → ViewModel → (UseCase) → Repository → RemoteService → Supabase
```

```
lib/
├─ core/        router (go_router), error, state, storage seguro, theme, widgets comunes
├─ features/
│  ├─ auth/        sesión, registro, login, splash
│  ├─ deals/       ofertas: listado, detalle, publicar, editar, reportar
│  ├─ stores/      catálogo de tiendas
│  └─ categories/  catálogo de categorías
└─ main.dart      MultiProvider con las dependencias
```

- Cada funcionalidad tiene `data`, `domain` y `presentation`. El repositorio es abstracto y su implementación usa el servicio remoto.
- Los ViewModels (`ChangeNotifier`) reciben sus dependencias por constructor desde Provider. Las vistas solo observan el ViewModel.
- Casos de uso con reglas reales: `PublishDealUseCase` (precio de oferta menor al original, título mínimo, fecha futura, URL válida) y `GetActiveDealsUseCase` (descarta ofertas vencidas).
- Los errores técnicos se traducen a mensajes claros en `core/error`.

### Navegación (go_router)

| Ruta | Pantalla | Protegida |
| --- | --- | --- |
| `/splash` | Restaura la sesión | No |
| `/sign-in`, `/sign-up` | Autenticación | No |
| `/deals` | Listado y filtros | Sí |
| `/deals/new` | Publicar oferta | Sí |
| `/deals/:dealId` | Detalle (parámetro) | Sí |
| `/deals/:dealId/edit` | Editar oferta | Sí |
| `/stores`, `/categories` | Catálogos | Sí |
| `/profile` | Mis ofertas y sesión | Sí |

Un `redirect` global lleva a `/sign-in` si no hay sesión y a `/deals` si ya la hay. La barra inferior usa `ShellRoute` (Ofertas, Tiendas, Categorías, Perfil).

## Datos, sesión y seguridad

- **Servicio remoto:** Supabase (Auth + PostgreSQL). Tablas: `profiles`, `stores` y `categories` (maestras) y `deals` (transaccional). El diagrama está en [`docs/entrega-final.md`](docs/entrega-final.md).
- **Sesión:** el token se guarda con `flutter_secure_storage`. `shared_preferences` se usa **solo** para el tema.
- **Sin datos de negocio offline:** si falla la red se muestra un mensaje y el botón Reintentar.
- **RLS:** lectura solo para usuarios autenticados; las ofertas solo se insertan con el `user_id` propio y solo su propietario puede editarlas o eliminarlas. Reportar como vencida usa la función `report_expired`.

## Pruebas

```powershell
dart format lib test
flutter analyze
flutter test
```

Las pruebas cubren ViewModels, validaciones, casos de uso, traducción de errores, orden de ofertas, tema y formularios de acceso.

## Limitaciones conocidas

- El rol (consumidor o cazador) se elige al registrarse y **solo se hace cumplir en la app**: la política de inserción de `deals` no verifica el rol en el servidor.
- `report_expired` puede ser invocada por cualquier usuario autenticado sobre cualquier oferta activa.
- No hay caché local: sin conexión no se ven datos.
- Tiendas y categorías se administran directamente en Supabase.

## Capturas
![Lista de las ofertas](docs/capturas/ListaOfertas.png)
![Detalle de la oferta](docs/capturas/DetalleOferta.png)
![Formulario y validación](docs/capturas/Formulario.png)
![Error de conexión](docs/capturas/ErrorConexión.png)
Ver [`docs/entrega-final.md`](docs/entrega-final.md) y la carpeta `docs/capturas/`.