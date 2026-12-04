package com.girocontrol.app.sensor;

import com.girocontrol.app.actions.AppActionLauncher.Eje;

import org.junit.Test;

import java.util.ArrayList;
import java.util.List;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

/**
 * Pruebas unitarias para la lógica de umbral, eje predominante y anti-repetición.
 */
public class GyroscopeControllerTest {

    @Test
    public void noDisparaPorDebajoDelUmbral() {
        List<Eje> disparados = new ArrayList<>();
        GyroscopeController controller = new GyroscopeController(new GyroscopeController.Listener() {
            @Override
            public void onValuesUpdated(float x, float y, float z, GyroscopeController.State state) {
            }

            @Override
            public void onAxisTriggered(Eje eje) {
                disparados.add(eje);
            }
        });

        controller.processSample(1.0f, -1.5f, 2.4f, 100L);
        assertTrue(disparados.isEmpty());
        assertEquals(GyroscopeController.State.READY, controller.getCurrentState());
    }

    @Test
    public void detectaEjePredominanteYEvitaRepeticionHastaEstabilidad() {
        List<Eje> disparados = new ArrayList<>();
        GyroscopeController controller = new GyroscopeController(new GyroscopeController.Listener() {
            @Override
            public void onValuesUpdated(float x, float y, float z, GyroscopeController.State state) {
            }

            @Override
            public void onAxisTriggered(Eje eje) {
                disparados.add(eje);
            }
        });

        // Dispara X (3.0 > 2.5)
        controller.processSample(3.0f, 1.0f, 0.5f, 100L);
        assertEquals(1, disparados.size());
        assertEquals(Eje.X, disparados.get(0));
        assertEquals(GyroscopeController.State.WAITING_FOR_STABILITY, controller.getCurrentState());

        // Mantiene movimiento en Y o X: NO debe disparar otra acción
        controller.processSample(3.2f, 4.0f, 0.2f, 200L);
        assertEquals(1, disparados.size());

        // Regresa a posición estable (valores < 0.6)
        controller.processSample(0.1f, 0.2f, 0.1f, 300L);
        // Aún no pasan 300 ms
        assertEquals(GyroscopeController.State.WAITING_FOR_STABILITY, controller.getCurrentState());

        // Pasan 300 ms en posición estable -> vuelve a READY
        controller.processSample(0.1f, 0.1f, 0.1f, 650L);
        assertEquals(GyroscopeController.State.READY, controller.getCurrentState());

        // Nuevo movimiento predominante en Y -> dispara Y
        controller.processSample(0.5f, -3.5f, 1.0f, 700L);
        assertEquals(2, disparados.size());
        assertEquals(Eje.Y, disparados.get(1));
    }

    @Test
    public void detectaEjeZNegativoComoPredominante() {
        List<Eje> disparados = new ArrayList<>();
        GyroscopeController controller = new GyroscopeController(new GyroscopeController.Listener() {
            @Override
            public void onValuesUpdated(float x, float y, float z, GyroscopeController.State state) {
            }

            @Override
            public void onAxisTriggered(Eje eje) {
                disparados.add(eje);
            }
        });

        controller.processSample(0.4f, 0.8f, -2.9f, 100L);
        assertEquals(1, disparados.size());
        assertEquals(Eje.Z, disparados.get(0));
    }
}
