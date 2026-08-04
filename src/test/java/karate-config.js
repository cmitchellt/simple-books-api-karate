// karate-config.js se ejecuta UNA vez antes de cada feature.
// Es el lugar central para variables de entorno: baseUrl, timeouts, credenciales, etc.
// Todo lo que retornes aquí queda disponible como variable global en cualquier .feature.

function fn() {
  // Dominio oficial segun la documentacion actual del servicio.
  // (Existe un dominio viejo en glitch.me usado en tutoriales antiguos, no lo uses).
  var config = {
    baseUrl: 'https://simple-books-api.click'
  };

  // Timeout mas alto que el default porque este servicio puede tardar
  // en responder tras un periodo de inactividad.
  karate.configure('connectTimeout', 15000);
  karate.configure('readTimeout', 15000);

  // -------------------------------------------------------------------
  // AUTENTICACION: se genera UN SOLO token para toda la suite.
  // karate.callSingle asegura que este feature se ejecute una unica vez
  // sin importar cuantos features o escenarios lo necesiten despues,
  // evitando registrar un cliente nuevo (y gastar cuota) en cada escenario.
  // -------------------------------------------------------------------
  var authResult = karate.callSingle('classpath:karate/auth/get-token.feature', config);
  config.authToken = authResult.token;

  return config;
}
