package com.girocontrol.app.sensor;

import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.SystemClock;

import com.girocontrol.app.actions.AppActionLauncher.Eje;

/**
 * Controlador del giroscopio con máquina de estados para evitar disparos repetidos
 * y exigir retorno a posición estable antes de ejecutar una nueva acción.
 */
public class GyroscopeController implements SensorEventListener {

    public static final float DEFAULT_ACTIVATION_THRESHOLD = 2.5f;
    public static final float DEFAULT_STABILITY_THRESHOLD = 0.6f;
    public static final long STABILITY_HOLD_MS = 300L;

    public enum State {
        READY,
        WAITING_FOR_STABILITY
    }

    public interface Listener {
        void onValuesUpdated(float x, float y, float z, State state);
        void onAxisTriggered(Eje eje);
    }

    private final SensorManager sensorManager;
    private final Sensor gyroscopeSensor;
    private Listener listener;

    private float activationThreshold = DEFAULT_ACTIVATION_THRESHOLD;
    private float stabilityThreshold = DEFAULT_STABILITY_THRESHOLD;
    private State currentState = State.READY;
    private long stableSinceMs = -1L;
    private boolean isListening = false;

    public GyroscopeController(Context context, Listener listener) {
        this.sensorManager = (SensorManager) context.getSystemService(Context.SENSOR_SERVICE);
        this.gyroscopeSensor = sensorManager != null
                ? sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
                : null;
        this.listener = listener;
    }

    /**
     * Constructor auxiliar para pruebas unitarias de la máquina de estados sin hardware.
     */
    GyroscopeController(Listener listener) {
        this.sensorManager = null;
        this.gyroscopeSensor = null;
        this.listener = listener;
    }

    public boolean hasGyroscope() {
        return gyroscopeSensor != null;
    }

    public boolean isListening() {
        return isListening;
    }

    public State getCurrentState() {
        return currentState;
    }

    public float getActivationThreshold() {
        return activationThreshold;
    }

    public void setActivationThreshold(float threshold) {
        this.activationThreshold = Math.max(1.0f, threshold);
        this.stabilityThreshold = Math.min(DEFAULT_STABILITY_THRESHOLD, this.activationThreshold * 0.3f);
    }

    public void setListener(Listener listener) {
        this.listener = listener;
    }

    public boolean start() {
        if (sensorManager == null || gyroscopeSensor == null) {
            return false;
        }
        if (!isListening) {
            currentState = State.READY;
            stableSinceMs = -1L;
            isListening = sensorManager.registerListener(
                    this,
                    gyroscopeSensor,
                    SensorManager.SENSOR_DELAY_UI
            );
        }
        return isListening;
    }

    public void stop() {
        if (sensorManager != null && isListening) {
            sensorManager.unregisterListener(this);
            isListening = false;
        }
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (event.sensor.getType() != Sensor.TYPE_GYROSCOPE || event.values.length < 3) {
            return;
        }
        processSample(
                event.values[0],
                event.values[1],
                event.values[2],
                SystemClock.elapsedRealtime()
        );
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
        // No requiere acción adicional
    }

    /**
     * Evalúa una muestra (x, y, z) en rad/s y actualiza la máquina de estados.
     */
    public void processSample(float x, float y, float z, long nowMs) {
        float absX = Math.abs(x);
        float absY = Math.abs(y);
        float absZ = Math.abs(z);
        float maxAbs = Math.max(absX, Math.max(absY, absZ));

        Eje triggeredAxis = null;

        if (currentState == State.READY) {
            if (maxAbs >= activationThreshold) {
                triggeredAxis = resolvePredominantAxis(absX, absY, absZ);
                currentState = State.WAITING_FOR_STABILITY;
                stableSinceMs = -1L;
            }
        } else {
            // Esperando que los 3 ejes regresen a una posición estable
            if (maxAbs < stabilityThreshold) {
                if (stableSinceMs < 0L) {
                    stableSinceMs = nowMs;
                } else if (nowMs - stableSinceMs >= STABILITY_HOLD_MS) {
                    currentState = State.READY;
                    stableSinceMs = -1L;
                }
            } else {
                stableSinceMs = -1L;
            }
        }

        if (listener != null) {
            listener.onValuesUpdated(x, y, z, currentState);
            if (triggeredAxis != null) {
                listener.onAxisTriggered(triggeredAxis);
            }
        }
    }

    private static Eje resolvePredominantAxis(float absX, float absY, float absZ) {
        if (absX >= absY && absX >= absZ) {
            return Eje.X;
        } else if (absY >= absX && absY >= absZ) {
            return Eje.Y;
        } else {
            return Eje.Z;
        }
    }
}
