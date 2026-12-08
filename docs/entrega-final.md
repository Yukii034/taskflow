# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/Yukii034/taskflow.git
- APK: https://uleam-my.sharepoint.com/:f:/r/personal/e1350140990_live_uleam_edu_ec/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fe1350140990%5Flive%5Fuleam%5Fedu%5Fec%2FDocuments%2Ftaskflow%20APK&share=cgqPpoUjUXXOSogFbynOUutSEgUDHR7XQ%5FjxshzFgXG4tY%5F0Uw 
- Problema que resuelve: Un estudiante tiene actividades académicas dispersas y necesita saber cuáles siguen pendientes. TaskFlow permite listar, consultar, crear, editar y eliminar tareas, además de buscarlas y filtrarlas.
- Usuario objetivo: Estudiante que organiza sus tareas académicas.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

**Captura 1:** la lista de tareas del usuario 2 cargada desde JSONPlaceholder, con un icono que indica si cada tarea está pendiente o completada.

![Detalle de una tarea](capturas/02-detalle-tarea.png)

**Captura 2:** el detalle de una tarea completada, con su prioridad, estado, usuario y los botones para cambiar el estado, editar el título y eliminar.

![Edición de una tarea](capturas/07-edicion-tarea.png)

**Captura 3:** el diálogo "Editar título", que permite cambiar el título de una tarea desde el detalle.

![Formulario de nueva tarea](capturas/03-formulario.png)

**Captura 4:** el formulario "Nueva tarea", con título, descripción, prioridad y una fecha límite opcional.

![Búsqueda por título](capturas/08-filtro-basico.png)

**Captura 5:** la búsqueda por título; al escribir "Pru" solo aparece la tarea que coincide.

![Filtro de solo pendientes](capturas/09-filtro-pendientes.png)

**Captura 6:** el filtro "Solo pendientes" activado junto con el texto de búsqueda, que muestra únicamente las tareas pendientes que coinciden.

![Error de ruta (HTTP 404)](capturas/04-error-ruta.png)

**Captura 7:** el error "La API respondió con HTTP 404." al pedir una ruta inexistente, con el botón Reintentar.

![Error de conexión](capturas/05-error-conexion.png)

**Captura 8:** el mensaje "Revisa tu conexión a internet." cuando no hay red, con la opción de reintentar.

![Error de tiempo de espera](capturas/06-error-servidor.png)

**Captura 9:** el mensaje "El servidor tardó demasiado." cuando la API no responde a tiempo.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: JSONPlaceholder, `GET https://jsonplaceholder.typicode.com/todos?userId=2`; también POST, PATCH y DELETE sobre `/todos`.
- Flujo comprobado: listar tareas, abrir el detalle y crear una tarea.
- Pruebas: `flutter analyze` sin problemas y `flutter test` con todas las pruebas aprobadas.
- Limitación conocida: JSONPlaceholder simula las escrituras, por lo que los cambios no se guardan de forma permanente.