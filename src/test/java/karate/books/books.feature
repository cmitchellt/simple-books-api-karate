Feature: Consulta de libros - Simple Books API
  # Endpoints publicos, no requieren autenticacion.

  # 'Background' corre ANTES de cada Scenario del feature.
  # Aqui defino la ruta base del recurso, reutilizando la variable 'baseUrl'
  # que viene de karate-config.js
  Background:
    * url baseUrl

  # -----------------------------------------------------------------------
  # ESCENARIO 1: GET simple, sin parametros
  # -----------------------------------------------------------------------
  Scenario: Obtener la lista completa de libros disponibles

    # 'Given' arma la peticion. 'path' concatena el segmento de URL al baseUrl.
    Given path 'books'

    # 'When' ejecuta la peticion con el verbo HTTP indicado.
    When method GET

    # 'Then' hace las aserciones. status valida el codigo HTTP.
    Then status 200

    # 'match' valida ESTRUCTURA y CONTENIDO de la respuesta.
    # response es una variable implicita que contiene el body de la respuesta.
    # '#[]' significa "un array de cualquier tamano".
    And match response == '#[]'

    # Aqui valido la ESTRUCTURA de cada elemento del array (requisito del reto).
    # '#number' y '#string' son "marcadores de tipo" de Karate: no comparan
    # el valor exacto, comparan que el campo exista y sea de ese tipo de dato.
    And match each response ==
      """
      {
        id: '#number',
        name: '#string',
        type: '#string',
        available: '#boolean'
      }
      """

  # -----------------------------------------------------------------------
  # ESCENARIO 2: GET con query param - filtrar solo libros disponibles
  # -----------------------------------------------------------------------
  Scenario: Filtrar libros disponibles usando query param

    Given path 'books'
    # 'param' agrega un query string: ?type=fiction en este caso
    And param type = 'fiction'
    When method GET
    Then status 200
    And match each response[*].type == 'fiction'

  # -----------------------------------------------------------------------
  # ESCENARIO 3: GET de un recurso especifico por ID (dato conocido, no dinamico)
  # -----------------------------------------------------------------------
  Scenario: Obtener el detalle de un libro por ID valido

    Given path 'books', 1
    When method GET
    Then status 200
    # Validacion de DATO ESPECIFICO en la respuesta (requisito del reto):
    # aqui SI comparo el valor exacto del campo id, no solo el tipo.
    And match response.id == 1
    And match response.name == '#string'

  # -----------------------------------------------------------------------
  # ESCENARIO 4: Caso negativo - ID inexistente debe devolver 404
  # -----------------------------------------------------------------------
  Scenario: Solicitar un libro con ID inexistente devuelve 404

    Given path 'books', 999999
    When method GET
    Then status 404
