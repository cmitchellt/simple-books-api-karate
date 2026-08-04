# Simple Books API - Automatización de servicios con Karate Framework

## Descripción

Proyecto de automatización de pruebas para la API pública Simple Books API, desarrollado con Karate Framework, Java, JUnit 5 y Maven.

El proyecto forma parte de un reto de automatización y cubre operaciones de consulta, creación, actualización y eliminación de recursos. También incluye validaciones positivas, negativas, estructura de respuestas JSON y manejo de datos dinámicos.

## API utilizada

- API: Simple Books API
- URL base: [Simple Books API](https://simple-books-api.click)
- Tipo de servicio: REST
- Formato principal de respuesta: JSON

## Tecnologías utilizadas

- Java 17 o superior
- Maven
- Karate Framework
- JUnit 5
- Simple Books API

## Cobertura del reto

| Requisito | Implementación |
|---|---|
| GET | Consultas de libros y órdenes |
| POST | Registro dinámico de cliente API y creación de órdenes |
| PATCH | Actualización del nombre del cliente en una orden |
| DELETE | Eliminación de una orden |
| Códigos HTTP | Validaciones de 200, 201, 204, 400 y 404 |
| Estructura JSON | Validaciones con `match`, `match each`, tipos y esquemas |
| Datos específicos | Validación de IDs, nombres, tipos y mensajes de error |
| Datos dinámicos | Captura y reutilización del `orderId` generado por el servidor |
| Autenticación | Generación dinámica de `accessToken` mediante registro de cliente |

## Estructura del proyecto

```text
simple-books-api-karate/
├── pom.xml
├── README.md
├── .gitignore
└── src/
    └── test/
        └── java/
            ├── karate-config.js
            └── karate/
                ├── TestRunner.java
                ├── auth/
                │   └── get-token.feature
                ├── books/
                │   └── books.feature
                └── orders/
                    └── orders.feature
```

## Descripción de los archivos principales

### `karate-config.js`

Contiene la configuración global de Karate:

- URL base de la API.
- Timeouts de conexión y lectura.
- Generación centralizada del token de autenticación.
- Exposición de variables globales para los archivos `.feature`.

### `TestRunner.java`

Runner de JUnit 5 utilizado para ejecutar los archivos `.feature` ubicados dentro del paquete `karate`.

### `get-token.feature`

Realiza el registro dinámico de un cliente API y obtiene un `accessToken`.

El nombre y correo del cliente se generan utilizando un timestamp para evitar conflictos por registros duplicados.

### `books.feature`

Contiene las pruebas para los endpoints públicos de libros.

### `orders.feature`

Contiene las pruebas autenticadas para la gestión de órdenes y el flujo CRUD completo.

## Escenarios automatizados

### Autenticación

- Registrar dinámicamente un cliente API.
- Generar un correo y nombre de cliente únicos.
- Obtener un `accessToken`.
- Compartir el token con los escenarios que requieren autenticación.

### Libros

- Obtener la lista completa de libros.
- Validar que la respuesta sea un arreglo.
- Validar la estructura de cada libro.
- Filtrar libros mediante query parameters.
- Consultar un libro por su ID.
- Validar datos específicos de un libro.
- Consultar un ID inexistente y validar la respuesta `404`.

### Órdenes

- Crear una orden mediante `POST`.
- Validar el código de respuesta `201`.
- Capturar dinámicamente el `orderId`.
- Consultar la orden creada mediante `GET`.
- Validar los datos de la orden.
- Actualizar la orden mediante `PATCH`.
- Comprobar mediante `GET` que la actualización fue aplicada.
- Eliminar la orden mediante `DELETE`.
- Comprobar mediante `GET` que la orden eliminada devuelve `404`.
- Consultar las órdenes del cliente autenticado.
- Rechazar la creación de una orden con un `bookId` inválido.
- Rechazar la actualización de una orden inexistente.

## Manejo de datos dinámicos

El flujo principal de órdenes captura el identificador generado por la API después de crear una orden:

```gherkin
* def orderId = response.orderId
```

El mismo identificador es reutilizado durante la ejecución para:

- Consultar la orden mediante `GET`.
- Actualizar la orden mediante `PATCH`.
- Verificar la actualización mediante otro `GET`.
- Eliminar la orden mediante `DELETE`.
- Confirmar que la orden ya no existe mediante un último `GET`.

De esta forma, la automatización no depende de IDs estáticos o previamente conocidos.

## Autenticación dinámica

La API requiere autenticación para gestionar órdenes.

El archivo `karate-config.js` invoca el feature de autenticación mediante:

```javascript
karate.callSingle()
```

Esto permite generar un único token para la ejecución y compartirlo con los features protegidos.

El token no se almacena directamente en el repositorio ni se encuentra escrito manualmente en el código.

## Validaciones implementadas

El proyecto utiliza validaciones de Karate para comprobar:

- Códigos de estado HTTP.
- Existencia de campos.
- Tipos de datos.
- Estructura de arreglos y objetos.
- Datos específicos en las respuestas.
- Mensajes de error.
- Resultado real de las operaciones de actualización y eliminación.

Ejemplos:

```gherkin
Then status 200
And match response == '#[]'
And match response.id == 1
And match response.name == '#string'
And match response contains { bookId: 1, customerName: 'Christopher Mitchell' }
```

## Casos negativos

Además de los flujos exitosos, el proyecto incluye validaciones negativas:

- Consultar un libro inexistente y esperar `404`.
- Crear una orden con un `bookId` inválido y esperar `400`.
- Actualizar una orden inexistente y esperar `404`.
- Consultar una orden después de eliminarla y esperar `404`.

## Requisitos previos

Antes de ejecutar el proyecto se debe contar con:

- Java 17 o superior.
- Maven 3.8 o superior.
- Acceso a Internet.
- Acceso a la API pública utilizada.

## Verificar las herramientas

En PowerShell:

```powershell
java --version
mvn -version
```

## Ejecución completa

Desde la carpeta raíz del proyecto:

```powershell
mvn clean test
```

Resultado esperado:

```text
Tests run: 9
Failures: 0
Errors: 0
Skipped: 0
BUILD SUCCESS
```

## Ejecutar pruebas por tag

Si los escenarios tienen tags, se pueden filtrar mediante:

```powershell
mvn test '-Dkarate.options=--tags @smoke'
```

## Reporte de Karate

Después de ejecutar las pruebas, Karate genera el reporte HTML en:

```text
target/karate-reports/karate-summary.html
```

Para abrirlo en Windows:

```powershell
start target\karate-reports\karate-summary.html
```

El reporte contiene:

- Resultado de cada escenario.
- Pasos ejecutados.
- Solicitudes HTTP.
- URLs utilizadas.
- Headers.
- Payloads.
- Respuestas recibidas.
- Duración de la ejecución.
- Detalles de posibles errores.

## Decisiones técnicas

### Autenticación centralizada

El token se genera una sola vez para la suite utilizando `karate.callSingle()`.

Esto evita registrar un cliente API nuevo para cada escenario y permite reutilizar la autenticación entre los features protegidos.

### Datos únicos para el cliente API

El correo y nombre del cliente se construyen utilizando un timestamp.

Esto evita errores por intentar registrar repetidamente el mismo cliente.

### Flujo CRUD encadenado

La creación, consulta, actualización y eliminación se realizan sobre una misma orden.

El identificador obtenido en el `POST` se reutiliza en las solicitudes posteriores, permitiendo validar el ciclo completo del recurso.

### Verificación posterior al PATCH

Después de actualizar la orden, se realiza una consulta adicional para confirmar que el valor fue realmente modificado.

No se valida únicamente el código `204`.

### Verificación posterior al DELETE

Después de eliminar la orden, se ejecuta una consulta adicional y se valida que la API responda con `404`.

Esto comprueba que el recurso fue eliminado realmente.

### Uso de `match contains`

Para la consulta de órdenes se utiliza `match contains` cuando solo se requiere validar campos específicos confirmados por el contrato del servicio.

Esto evita depender de campos adicionales que podrían cambiar o no estar documentados.

## Notas sobre el servicio

Simple Books API es un servicio público.

La configuración utiliza timeouts de conexión y lectura de 15 segundos para manejar posibles variaciones en el tiempo de respuesta del servicio.

El acceso a los endpoints de libros es público, mientras que los endpoints de órdenes requieren un token de autenticación.

## Control de versiones

El proyecto se mantiene en un repositorio independiente y no se mezcla con el proyecto de automatización Web desarrollado con Serenity BDD y Screenplay.

Los archivos generados y las configuraciones locales de los IDE se excluyen mediante `.gitignore`.

## Integración continua

La configuración de integración continua se implementará como parte del punto 4 del reto mediante Azure DevOps o Jenkins.

El pipeline deberá ejecutar:

```powershell
mvn clean test
```

y conservar o publicar los reportes generados por Karate cuando la herramienta de CI utilizada lo permita.