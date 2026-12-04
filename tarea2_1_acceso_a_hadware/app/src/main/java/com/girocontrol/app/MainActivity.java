package com.girocontrol.app;

import android.os.Bundle;

import androidx.appcompat.app.AppCompatActivity;
import androidx.fragment.app.Fragment;

import com.girocontrol.app.ui.GiroscopioFragment;
import com.girocontrol.app.ui.HistorialFragment;
import com.girocontrol.app.ui.InicioFragment;
import com.google.android.material.bottomnavigation.BottomNavigationView;

/**
 * Actividad principal que gestiona el BottomNavigationView entre Inicio, Giroscopio e Historial.
 */
public class MainActivity extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        BottomNavigationView bottomNav = findViewById(R.id.bottom_navigation);
        bottomNav.setOnItemSelectedListener(item -> {
            Fragment selectedFragment;
            int itemId = item.getItemId();

            if (itemId == R.id.nav_giroscopio) {
                selectedFragment = new GiroscopioFragment();
            } else if (itemId == R.id.nav_historial) {
                selectedFragment = new HistorialFragment();
            } else {
                selectedFragment = new InicioFragment();
            }

            getSupportFragmentManager()
                    .beginTransaction()
                    .replace(R.id.fragment_container, selectedFragment)
                    .commit();
            return true;
        });

        if (savedInstanceState == null) {
            bottomNav.setSelectedItemId(R.id.nav_inicio);
        }
    }
}
