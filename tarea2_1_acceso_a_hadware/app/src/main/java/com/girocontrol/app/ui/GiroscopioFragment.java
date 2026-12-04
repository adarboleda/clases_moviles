package com.girocontrol.app.ui;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ProgressBar;
import android.widget.SeekBar;
import android.widget.TextView;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AlertDialog;
import androidx.core.content.ContextCompat;
import androidx.fragment.app.Fragment;

import com.girocontrol.app.R;
import com.girocontrol.app.actions.AppActionLauncher;
import com.girocontrol.app.actions.AppActionLauncher.Eje;
import com.girocontrol.app.actions.AppActionLauncher.LaunchResult;
import com.girocontrol.app.data.HistorialDbHelper;
import com.girocontrol.app.sensor.GyroscopeController;
import com.girocontrol.app.sensor.GyroscopeController.State;
import com.google.android.material.card.MaterialCardView;
import com.google.android.material.switchmaterial.SwitchMaterial;

import java.util.Locale;

/**
 * Pantalla principal del sensor que muestra X, Y, Z en tiempo real y dispara las acciones.
 */
public class GiroscopioFragment extends Fragment implements GyroscopeController.Listener {

    private GyroscopeController gyroscopeController;
    private HistorialDbHelper dbHelper;

    private MaterialCardView cardEstado;
    private TextView tvEstadoDetector;
    private TextView tvValorX;
    private TextView tvValorY;
    private TextView tvValorZ;
    private ProgressBar progressX;
    private ProgressBar progressY;
    private ProgressBar progressZ;
    private SwitchMaterial switchDeteccion;
    private TextView tvUmbral;
    private SeekBar seekBarUmbral;
    private TextView tvUltimaAccion;

    @Nullable
    @Override
    public View onCreateView(@NonNull LayoutInflater inflater,
                             @Nullable ViewGroup container,
                             @Nullable Bundle savedInstanceState) {
        return inflater.inflate(R.layout.fragment_giroscopio, container, false);
    }

    @Override
    public void onViewCreated(@NonNull View view, @Nullable Bundle savedInstanceState) {
        super.onViewCreated(view, savedInstanceState);

        cardEstado = view.findViewById(R.id.card_estado);
        tvEstadoDetector = view.findViewById(R.id.tv_estado_detector);
        tvValorX = view.findViewById(R.id.tv_valor_x);
        tvValorY = view.findViewById(R.id.tv_valor_y);
        tvValorZ = view.findViewById(R.id.tv_valor_z);
        progressX = view.findViewById(R.id.progress_x);
        progressY = view.findViewById(R.id.progress_y);
        progressZ = view.findViewById(R.id.progress_z);
        switchDeteccion = view.findViewById(R.id.switch_deteccion);
        tvUmbral = view.findViewById(R.id.tv_umbral);
        seekBarUmbral = view.findViewById(R.id.seekbar_umbral);
        tvUltimaAccion = view.findViewById(R.id.tv_ultima_accion);

        dbHelper = new HistorialDbHelper(requireContext());
        gyroscopeController = new GyroscopeController(requireContext(), this);

        configurarControles();
    }

    private void configurarControles() {
        actualizarTextoUmbral(gyroscopeController.getActivationThreshold());

        if (!gyroscopeController.hasGyroscope()) {
            switchDeteccion.setChecked(false);
            switchDeteccion.setEnabled(false);
            seekBarUmbral.setEnabled(false);
            actualizarBannerEstado(
                    getString(R.string.giro_estado_sin_sensor),
                    R.color.status_error,
                    R.color.status_error_bg
            );
            return;
        }

        switchDeteccion.setOnCheckedChangeListener((buttonView, isChecked) -> {
            if (isChecked) {
                gyroscopeController.start();
                actualizarEstadoSegunDetector(gyroscopeController.getCurrentState());
            } else {
                gyroscopeController.stop();
                actualizarBannerEstado(
                        getString(R.string.giro_estado_pausado),
                        R.color.status_warn,
                        R.color.status_warn_bg
                );
            }
        });

        seekBarUmbral.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            @Override
            public void onProgressChanged(SeekBar seekBar, int progress, boolean fromUser) {
                float nuevoUmbral = 1.0f + (progress * 0.1f);
                gyroscopeController.setActivationThreshold(nuevoUmbral);
                actualizarTextoUmbral(nuevoUmbral);
            }

            @Override
            public void onStartTrackingTouch(SeekBar seekBar) {
            }

            @Override
            public void onStopTrackingTouch(SeekBar seekBar) {
            }
        });
    }

    @Override
    public void onResume() {
        super.onResume();
        if (gyroscopeController.hasGyroscope() && switchDeteccion.isChecked()) {
            gyroscopeController.start();
            actualizarEstadoSegunDetector(gyroscopeController.getCurrentState());
        }
    }

    @Override
    public void onPause() {
        super.onPause();
        gyroscopeController.stop();
    }

    @Override
    public void onValuesUpdated(float x, float y, float z, State state) {
        if (!isAdded()) {
            return;
        }

        tvValorX.setText(String.format(Locale.US, "%.2f", x));
        tvValorY.setText(String.format(Locale.US, "%.2f", y));
        tvValorZ.setText(String.format(Locale.US, "%.2f", z));

        float umbral = gyroscopeController.getActivationThreshold();
        progressX.setProgress(calcularProgreso(x, umbral));
        progressY.setProgress(calcularProgreso(y, umbral));
        progressZ.setProgress(calcularProgreso(z, umbral));

        actualizarEstadoSegunDetector(state);
    }

    @Override
    public void onAxisTriggered(Eje eje) {
        if (!isAdded()) {
            return;
        }

        LaunchResult result = AppActionLauncher.launchForAxis(requireContext(), eje);

        if (result.isSuccess()) {
            dbHelper.insertarAccion(eje.getEtiqueta(), result.getAppName());
            tvUltimaAccion.setText(eje.getEtiqueta() + " → " + result.getAppName());
            Toast.makeText(requireContext(), result.getMessage(), Toast.LENGTH_SHORT).show();
        } else {
            tvUltimaAccion.setText(eje.getEtiqueta() + " → " + result.getMessage());
            new AlertDialog.Builder(requireContext())
                    .setTitle(result.getAppName())
                    .setMessage(result.getMessage())
                    .setPositiveButton(R.string.aceptar, null)
                    .show();
        }
    }

    private int calcularProgreso(float valor, float umbral) {
        int porcentaje = Math.round((Math.abs(valor) / umbral) * 100f);
        return Math.min(100, Math.max(0, porcentaje));
    }

    private void actualizarTextoUmbral(float umbral) {
        tvUmbral.setText(String.format(Locale.getDefault(), getString(R.string.giro_umbral_label), umbral));
    }

    private void actualizarEstadoSegunDetector(State state) {
        if (state == State.READY) {
            actualizarBannerEstado(
                    getString(R.string.giro_estado_listo),
                    R.color.status_ok,
                    R.color.status_ok_bg
            );
        } else {
            actualizarBannerEstado(
                    getString(R.string.giro_estado_esperando),
                    R.color.status_warn,
                    R.color.status_warn_bg
            );
        }
    }

    private void actualizarBannerEstado(String texto, int colorTextoRes, int colorFondoRes) {
        if (!isAdded()) {
            return;
        }
        tvEstadoDetector.setText(texto);
        tvEstadoDetector.setTextColor(ContextCompat.getColor(requireContext(), colorTextoRes));
        cardEstado.setCardBackgroundColor(ContextCompat.getColor(requireContext(), colorFondoRes));
    }
}
