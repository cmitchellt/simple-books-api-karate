package karate;

import com.intuit.karate.junit5.Karate;

/**
 * Runner unico del proyecto. A diferencia de Cucumber, Karate no necesita
 * step definitions en Java: la logica vive directamente en los .feature.
 * Este runner solo le dice a JUnit 5 donde buscar los features y los ejecuta.
 */
class TestRunner {

    // Ejecuta TODOS los .feature dentro del paquete karate (y subpaquetes)
    @Karate.Test
    Karate testAll() {
        return Karate.run().relativeTo(getClass());
    }
}
