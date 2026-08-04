Feature: Registro de cliente API y obtencion de token de acceso

  # Este feature NO se corre como test independiente en el reporte final,
  # se invoca desde karate-config.js con callSingle para generar el token
  # que usan todos los demas features que necesitan autenticacion (orders).

  Background:
    # clientEmail y clientName deben ser unicos por cada ejecucion.
    # La API devuelve 409 "API client already registered" si repites
    # el mismo par de valores, por eso se genera con timestamp.
    * def uniqueSuffix = java.lang.System.currentTimeMillis() + ''
    * def randomEmail = 'karate.qa.' + uniqueSuffix + '@test.com'
    * def randomClientName = 'karate-automation-client-' + uniqueSuffix

  Scenario: Registrar un nuevo cliente API y capturar el accessToken

    Given url baseUrl
    And path 'api-clients'
    And request { clientName: '#(randomClientName)', clientEmail: '#(randomEmail)' }
    When method POST
    Then status 201
    And match response.accessToken == '#string'

    # 'token' queda disponible para quien invoque este feature,
    # porque Karate expone todas las variables definidas al final
    # del Background/Scenario al caller de callSingle.
    * def token = response.accessToken
