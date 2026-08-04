Feature: Gestion de ordenes - Simple Books API
  # Endpoints protegidos: requieren header Authorization con Bearer token.
  # El token viene de karate-config.js (se genera una sola vez para toda la suite).

  Background:
    * url baseUrl
    * def authHeader = 'Bearer ' + authToken
    * configure headers = { Authorization: '#(authHeader)' }

  # =========================================================================
  # ESCENARIO PRINCIPAL: flujo CRUD completo encadenado sobre UNA misma orden.
  # Aqui se cubren los 3 metodos que faltaban (POST, PATCH, DELETE) y el
  # manejo de dato dinamico (orderId generado por el servidor en el POST).
  # =========================================================================
  Scenario: Crear, consultar, actualizar y eliminar una orden de principio a fin

    # --- POST: crear la orden ---
    Given path 'orders'
    And request { bookId: 1, customerName: 'Christopher Mitchell' }
    When method POST
    # Codigo 201 = recurso creado (validacion de status code)
    Then status 201
    # Validacion de estructura de la respuesta de creacion
    And match response == { created: '#boolean', orderId: '#string' }
    And match response.created == true

    # Captura el ID generado dinamicamente por el servidor.
    # Esta variable se reutiliza en TODOS los pasos siguientes: es el
    # requisito de "manejo de datos dinamicos" del reto.
    * def orderId = response.orderId

    # --- GET: confirmar que la orden recien creada existe con los datos correctos ---
    Given path 'orders', orderId
    When method GET
    Then status 200
    # match contains valida SOLO los campos que la documentacion oficial
    # confirma (bookId, customerName). No asumo otros campos no documentados
    # para no fabricar aserciones sobre un contrato que no esta publicado.
    And match response contains { bookId: 1, customerName: 'Christopher Mitchell' }

    # --- PATCH: actualizar el nombre del cliente en la orden ---
    Given path 'orders', orderId
    And request { customerName: 'Christopher Mitchell Updated' }
    When method PATCH
    # La API de Simple Books devuelve 204 No Content en actualizaciones exitosas
    Then status 204

    # --- GET: confirmar que el PATCH se aplico de verdad, no solo que devolvio 204 ---
    Given path 'orders', orderId
    When method GET
    Then status 200
    And match response.customerName == 'Christopher Mitchell Updated'

    # --- DELETE: eliminar la orden ---
    Given path 'orders', orderId
    When method DELETE
    Then status 204

    # --- GET: confirmar que la orden ya no existe (404) ---
    # Esto prueba que el DELETE realmente elimino el recurso y no solo
    # devolvio un status code sin efecto real.
    Given path 'orders', orderId
    When method GET
    Then status 404

  # =========================================================================
  # ESCENARIO: listar todas las ordenes del cliente autenticado
  # =========================================================================
  Scenario: Obtener la lista de ordenes del cliente autenticado

    Given path 'orders'
    When method GET
    Then status 200
    And match response == '#[]'

  # =========================================================================
  # ESCENARIOS NEGATIVOS: validan que la seguridad y las validaciones
  # de entrada del servicio funcionan como se espera. Sustentan que no
  # solo se ha probado el camino feliz.
  # =========================================================================

  Scenario: Rechazar la creacion de una orden con bookId inexistente

    Given path 'orders'
    And request { bookId: 999999, customerName: 'Libro Inexistente' }
    When method POST
    Then status 400
    And match response.error == 'Invalid or missing bookId.'

  Scenario: Rechazar la actualizacion de una orden con ID inexistente

    Given path 'orders', 'id-que-no-existe-123'
    And request { customerName: 'No deberia aplicar' }
    When method PATCH
    Then status 404
