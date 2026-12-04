# DealHunter

DealHunter es un proyecto universitario desarrollado con Flutter para reunir
ofertas por tienda y categoría. Está dirigido a personas que buscan
promociones y a usuarios que quieren compartirlas.

## Requisitos y ejecución

Para ejecutar el proyecto se necesita Flutter SDK. Para probarlo en Android,
también se necesita Android SDK y un teléfono o emulador. Durante el desarrollo
se puede usar Chrome.

Desde la raíz del repositorio:

```powershell
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=TU_URL --dart-define=SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA
```

Sustituye los valores de ejemplo por la URL y la clave pública del proyecto
Supabase. Pide ambos datos al equipo por privado.

## Tiendas y Categorías

Las pantallas consultan Supabase y muestran cuatro estados: carga, datos,
lista vacía y error. Cuando falla una consulta, el usuario puede pulsar
**Reintentar**.

Los catálogos de tiendas y categorías son de solo lectura para la app. El equipo
administra sus datos en Supabase para mantener una lista común y evitar
registros duplicados. Las políticas RLS limitan la lectura a usuarios con sesión.

## Arquitectura

Las funcionalidades se organizan por capas. En Tiendas y Categorías, la
pantalla observa al ViewModel, el ViewModel solicita datos al repositorio y
el repositorio usa el servicio remoto para consultar Supabase. Los scripts
`supabase/schema.sql` y `supabase/seed.sql` definen el esquema y los datos
iniciales.

## Verificación

```powershell
flutter analyze
flutter test
```

La verificación manual de Tiendas y Categorías con una sesión iniciada queda
pendiente hasta que se integre la pantalla de inicio de sesión.