package com.girocontrol.app.ui;

import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorManager;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.core.content.ContextCompat;
import androidx.fragment.app.Fragment;

import com.girocontrol.app.R;
import com.google.android.material.bottomnavigation.BottomNavigationView;
import com.google.android.material.button.MaterialButton;

/**
 * Pantalla de inicio que verifica la presencia del giroscopio y explica las reglas de control.
 */
public class InicioFragment extends Fragment {

    @Nullable
    @Override
    public View onCreateView(@NonNull LayoutInflater inflater,
                             @Nullable ViewGroup container,
                             @Nullable Bundle savedInstanceState) {
        return inflater.inflate(R.layout.fragment_inicio, container, false);
    }

    @Override
    public void onViewCreated(@NonNull View view, @Nullable Bundle savedInstanceState) {
        super.onViewCreated(view, savedInstanceState);

        TextView tvHardwareStatus = view.findViewById(R.id.tv_hardware_status);
        TextView tvHardwareDetail = view.findViewById(R.id.tv_hardware_detail);
        MaterialButton btnIrGiroscopio = view.findViewById(R.id.btn_ir_giroscopio);

        verificarGiroscopio(tvHardwareStatus, tvHardwareDetail);

        btnIrGiroscopio.setOnClickListener(v -> {
            if (getActivity() != null) {
                BottomNavigationView bottomNav = getActivity().findViewById(R.id.bottom_navigation);
                if (bottomNav != null) {
                    bottomNav.setSelectedItemId(R.id.nav_giroscopio);
                }
            }
        });
    }

    private void verificarGiroscopio(TextView tvStatus, TextView tvDetail) {
        Context context = requireContext();
        SensorManager sensorManager = (SensorManager) context.getSystemService(Context.SENSOR_SERVICE);
        Sensor gyroscope = sensorManager != null
                ? sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
                : null;

        if (gyroscope != null) {
            tvStatus.setText(R.string.inicio_sensor_disponible);
            tvStatus.setTextColor(ContextCompat.getColor(context, R.color.status_ok));
            tvDetail.setText("Sensor: " + gyroscope.getName() + " (" + gyroscope.getVendor() + ")");
        } else {
            tvStatus.setText(R.string.inicio_sensor_no_disponible);
            tvStatus.setTextColor(ContextCompat.getColor(context, R.color.status_error));
            tvDetail.setText("No es posible detectar rotaciones sin un sensor de giroscopio físico.");
        }
    }
}
