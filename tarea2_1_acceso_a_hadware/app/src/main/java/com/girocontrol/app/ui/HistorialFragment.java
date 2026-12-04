package com.girocontrol.app.ui;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AlertDialog;
import androidx.fragment.app.Fragment;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import com.girocontrol.app.R;
import com.girocontrol.app.data.AccionHistorial;
import com.girocontrol.app.data.HistorialAdapter;
import com.girocontrol.app.data.HistorialDbHelper;
import com.google.android.material.button.MaterialButton;

import java.util.List;

/**
 * Pantalla que muestra el historial de acciones registradas con fecha, hora, eje y aplicación.
 */
public class HistorialFragment extends Fragment {

    private HistorialDbHelper dbHelper;
    private HistorialAdapter adapter;
    private RecyclerView recyclerView;
    private TextView tvVacio;
    private MaterialButton btnLimpiar;

    @Nullable
    @Override
    public View onCreateView(@NonNull LayoutInflater inflater,
                             @Nullable ViewGroup container,
                             @Nullable Bundle savedInstanceState) {
        return inflater.inflate(R.layout.fragment_historial, container, false);
    }

    @Override
    public void onViewCreated(@NonNull View view, @Nullable Bundle savedInstanceState) {
        super.onViewCreated(view, savedInstanceState);

        dbHelper = new HistorialDbHelper(requireContext());
        adapter = new HistorialAdapter();

        recyclerView = view.findViewById(R.id.recycler_historial);
        tvVacio = view.findViewById(R.id.tv_historial_vacio);
        btnLimpiar = view.findViewById(R.id.btn_limpiar_historial);

        recyclerView.setLayoutManager(new LinearLayoutManager(requireContext()));
        recyclerView.setAdapter(adapter);

        btnLimpiar.setOnClickListener(v -> confirmarLimpieza());
    }

    @Override
    public void onResume() {
        super.onResume();
        cargarHistorial();
    }

    private void cargarHistorial() {
        List<AccionHistorial> registros = dbHelper.obtenerTodo();
        adapter.setItems(registros);

        boolean estaVacio = registros.isEmpty();
        tvVacio.setVisibility(estaVacio ? View.VISIBLE : View.GONE);
        recyclerView.setVisibility(estaVacio ? View.GONE : View.VISIBLE);
        btnLimpiar.setEnabled(!estaVacio);
    }

    private void confirmarLimpieza() {
        new AlertDialog.Builder(requireContext())
                .setTitle(R.string.historial_confirmar_limpiar_titulo)
                .setMessage(R.string.historial_confirmar_limpiar_msg)
                .setPositiveButton(R.string.aceptar, (dialog, which) -> {
                    dbHelper.limpiarHistorial();
                    cargarHistorial();
                })
                .setNegativeButton(R.string.cancelar, null)
                .show();
    }
}
