## TaskFlow

Aplicación Flutter para que un estudiante organice sus tareas académicas y sepa cuáles siguen pendientes. Permite listar, consultar, crear, editar el título y eliminar tareas, además de buscar y filtrar.

## Requisitos

- Flutter SDK
- Android SDK y un emulador o teléfono (o Windows con Modo de desarrollador activado)
- Conexión a internet para consultar la API

## Instalación

```bash
git clone https://github.com/Yukii034/taskflow.git
cd taskflow
flutter pub get
flutter run
```

## Arquitectura

View → ViewModel → Repository → TaskApiService → API

| Ruta | Contenido |
|------|-----------|
| `lib/main.dart` | Punto de entrada y construcción de dependencias |
| `lib/app/taskflow_app.dart` | Rutas con `go_router` (`/`, `/task/:id`, `/new`, `/settings`) |
| `lib/features/tasks/domain/` | Modelo `Task` |
| `lib/features/tasks/data/` | `TaskApiService` (Dio), `TaskRepository` y sus implementaciones |
| `lib/features/tasks/presentation/` | Pantallas, `TasksViewModel` y controles de búsqueda |
| `lib/core/` | `TaskFailure` y preferencias de usuario |
| `test/` | Pruebas del modelo, ViewModel y widgets |

## API y limitaciones

- API: JSONPlaceholder, `https://jsonplaceholder.typicode.com`
- Endpoints usados: `GET /todos?userId=2`, `POST /todos`, `PATCH /todos/:id`, `DELETE /todos/:id`
- Campos que llegan: `id`, `title`, `completed`, `userId`. `description` y `priority` se completan con valores por defecto o se guardan solo localmente.
- **JSONPlaceholder simula las escrituras: no guarda cambios permanentes.** Al actualizar o reiniciar, vuelven los datos originales.
- Las tareas nuevas reciben siempre el id 201, y editarlas puede fallar porque no existen realmente en el servidor.
- El nombre del usuario es una preferencia local (`shared_preferences`), no una sesión autenticada.

## Pruebas

```bash
flutter analyze
flutter test
```

## Capturas

Capturas del funcionamiento de la app en /docs/capturas

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas

- Lista: tarjetas de tareas y acción para crear.
- Detalle: información completa y futuras acciones de editar o eliminar.
- Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos

| Operación | Endpoint | Descripción |
|-----------|----------|-------------|
| GET | /tasks | listar tareas |
| GET | /tasks/:id | consultar detalle |
| POST | /tasks | crear tarea |
| PATCH | /tasks/:id | actualizar tarea |
| DELETE | /tasks/:id | eliminar tarea |

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

TaskFlow consulta las tareas desde JSONPlaceholder, una API pública de datos de prueba.

**URL exacta:** `https://jsonplaceholder.typicode.com/todos?userId=2`

**Parámetro:** `userId=2` filtra las tareas del usuario 2. Este valor está definido en la constante `userId` de `TaskApiService` (`lib/features/tasks/data/task_api_service.dart`).

### Campos que llegan de la API

| Campo remoto | Campo en TaskFlow | Descripción |
|--------------|-------------------|-------------|
| `id` | `id` | Identificador único de la tarea |
| `title` | `title` | Título de la tarea |
| `completed` | `isCompleted` | Estado: completada o pendiente |
| `userId` | `userId` | Usuario propietario de la tarea |

### Valores que TaskFlow completa por defecto

La API no entrega `description` ni `priority`, así que `Task.fromJson` usa valores de ejemplo:

- `description`: "Sin descripción (API)"
- `priority`: "Sin prioridad (API)"

Estos valores no vienen del servidor.

### Limitaciones actuales

Marcar una tarea como completada solo modifica una copia en memoria (`RemoteTaskRepository.save`). JSONPlaceholder no guarda cambios, así que al reiniciar la app el estado vuelve al valor remoto original. Las operaciones remotas (crear, editar, eliminar) se implementarán en sesiones posteriores.

### Flujo de datos

`main.dart` → `TasksViewModel.loadTasks()` → `RemoteTaskRepository.getTasks()` → `TaskApiService` (Dio, GET) → `Task.fromJson()` → `notifyListeners()` → lista y detalle.

## Estados de la lista de tareas

La pantalla "Mis tareas" distingue cuatro estados, controlados por `TasksViewModel`:

| Estado | Qué se muestra | Cómo provocarlo |
|--------|----------------|-----------------|
| Carga | Indicador circular de progreso | Abrir la app o pulsar el botón de actualizar; limitar la red del emulador si responde muy rápido |
| Éxito | Una tarjeta por cada tarea | Tener internet y un `userId` válido en `TaskApiService` |
| Vacío | Mensaje "Todavía no tienes tareas registradas." y botón **Actualizar** | Cambiar temporalmente `userId` a `9999` en `TaskApiService` y reiniciar |
| Error | Mensaje de error y botón **Reintentar** | Desactivar internet en el emulador y pulsar actualizar |

### Reintento

Al reactivar internet y pulsar **Reintentar**, `loadTasks()` vuelve a consultar la API y la lista se recupera sin reiniciar la aplicación. También se puede actualizar con el botón de la barra superior o deslizando hacia abajo (`RefreshIndicator`).

### Diferencia entre vacío y error

Una lista vacía es una respuesta válida del servidor; un error significa que no se pudo obtener la respuesta. Por eso tienen mensajes y botones distintos.

### Nota

Al actualizar se vuelve a leer el servidor, por lo que una tarea marcada como completada localmente vuelve a su estado remoto original.

## Operaciones CRUD (POST, PATCH, DELETE)

TaskFlow permite crear, editar el título y eliminar tareas mediante `TaskApiService`:

| Operación | Método HTTP | Endpoint | Dónde se usa |
|-----------|-------------|----------|--------------|
| Crear | POST | `/todos` | Botón "Nueva tarea" (formulario) |
| Editar título | PATCH | `/todos/:id` | Botón "Editar título" en el detalle |
| Eliminar | DELETE | `/todos/:id` | Botón "Eliminar" en el detalle, con confirmación |

### Importante: JSONPlaceholder simula las escrituras

JSONPlaceholder responde como si guardara los cambios, pero **no los persiste**. Por eso, al actualizar la lista o reiniciar la app, vuelven los datos originales. TaskFlow actualiza su lista en memoria solo después de recibir una respuesta correcta; si la petición falla, muestra un mensaje de error y no anuncia éxito.

La descripción y la prioridad se mantienen solo de forma local, porque la API únicamente conoce `title`, `completed` y `userId`.

## Manejo de errores

`RemoteTaskRepository` traduce las excepciones de Dio a `TaskFailure`, con mensajes comprensibles para el usuario. El detalle técnico solo se imprime en la consola.

| Situación | Mensaje mostrado | Cómo provocarla |
|-----------|------------------|-----------------|
| Sin conexión | "Revisa tu conexión a internet." | Desactivar internet y pulsar Actualizar |
| Tiempo agotado | "El servidor tardó demasiado." | Limitar la red del emulador |
| Respuesta HTTP (4xx/5xx) | "La API respondió con HTTP 404." | Cambiar temporalmente `/todos` por `/ruta-inexistente` |
| Datos inesperados | "La API devolvió datos inesperados." | Respuesta con formato distinto al esperado |

### Reintento y envíos repetidos

- La lista ofrece **Reintentar** tras un error de carga.
- Mientras se crea, edita o elimina una tarea, `isSaving` deshabilita los botones para evitar envíos duplicados (por ejemplo, dos POST). Se vuelve a habilitar en `finally`, incluso si hubo error.
- Las escrituras no se reintentan automáticamente, porque repetir un POST podría duplicar la creación.

## Preferencias locales

TaskFlow guarda el nombre del usuario con `shared_preferences` (`SharedPreferencesAsync`) bajo la clave `user_name`. Si no hay nada guardado, muestra "Estudiante".

Es una **preferencia local no sensible**, no una sesión autenticada: la API (JSONPlaceholder) no requiere login y no se guardan contraseñas ni tokens.

El nombre se muestra en la pantalla de Configuración y en el encabezado de la lista, y se conserva al cerrar y volver a abrir la app.

## Búsqueda y filtros

La lista permite buscar tareas por título (sin distinguir mayúsculas) y activar "Solo pendientes". Ambos filtros se combinan y trabajan sobre una lista derivada (`visibleTasks`): no modifican las tareas cargadas ni consultan de nuevo la API. El botón **Limpiar filtros** restablece el texto y el filtro.

Si ningún resultado coincide, se muestra "No hay resultados para estos filtros.", que es distinto del estado vacío de la API.

### Accesibilidad básica

- Los botones de solo icono tienen `tooltip`.
- El estado de cada tarea se comunica con un icono y una etiqueta semántica, no solo con color.
- Se comprobó la interfaz con tamaño de texto grande.