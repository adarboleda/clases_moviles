package com.girocontrol.app.actions;

import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.provider.MediaStore;

/**
 * Encapsula los Intents de Android asociados a cada eje predominante del giroscopio.
 */
public final class AppActionLauncher {

    public static final String WORD_PACKAGE = "com.microsoft.office.word";
    public static final String GOOGLE_URL = "https://www.google.com";

    public enum Eje {
        X("Eje X", "Microsoft Word"),
        Y("Eje Y", "Google / Navegador"),
        Z("Eje Z", "Reproductor Multimedia");

        private final String etiqueta;
        private final String nombreApp;

        Eje(String etiqueta, String nombreApp) {
            this.etiqueta = etiqueta;
            this.nombreApp = nombreApp;
        }

        public String getEtiqueta() {
            return etiqueta;
        }

        public String getNombreApp() {
            return nombreApp;
        }
    }

    public static class LaunchResult {
        private final boolean success;
        private final String appName;
        private final String message;

        public LaunchResult(boolean success, String appName, String message) {
            this.success = success;
            this.appName = appName;
            this.message = message;
        }

        public boolean isSuccess() {
            return success;
        }

        public String getAppName() {
            return appName;
        }

        public String getMessage() {
            return message;
        }
    }

    private AppActionLauncher() {
    }

    /**
     * Ejecuta la acción correspondiente al eje predominante detectado.
     */
    public static LaunchResult launchForAxis(Context context, Eje eje) {
        switch (eje) {
            case X:
                return launchMicrosoftWord(context);
            case Y:
                return launchGoogleBrowser(context);
            case Z:
                return launchMediaPlayer(context);
            default:
                return new LaunchResult(false, "Desconocido", "Eje no soportado.");
        }
    }

    private static LaunchResult launchMicrosoftWord(Context context) {
        PackageManager pm = context.getPackageManager();
        Intent launchIntent = pm.getLaunchIntentForPackage(WORD_PACKAGE);
        if (launchIntent == null) {
            return new LaunchResult(
                    false,
                    Eje.X.getNombreApp(),
                    "Microsoft Word no está instalado en este dispositivo."
            );
        }

        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            context.startActivity(launchIntent);
            return new LaunchResult(true, Eje.X.getNombreApp(), "Abriendo Microsoft Word.");
        } catch (ActivityNotFoundException e) {
            return new LaunchResult(
                    false,
                    Eje.X.getNombreApp(),
                    "No se pudo abrir Microsoft Word."
            );
        }
    }

    private static LaunchResult launchGoogleBrowser(Context context) {
        Intent browserIntent = new Intent(Intent.ACTION_VIEW, Uri.parse(GOOGLE_URL));
        browserIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);

        PackageManager pm = context.getPackageManager();
        if (browserIntent.resolveActivity(pm) == null) {
            return new LaunchResult(
                    false,
                    Eje.Y.getNombreApp(),
                    "No se encontró un navegador web instalado."
            );
        }

        try {
            context.startActivity(browserIntent);
            return new LaunchResult(true, Eje.Y.getNombreApp(), "Abriendo Google en el navegador.");
        } catch (ActivityNotFoundException e) {
            return new LaunchResult(
                    false,
                    Eje.Y.getNombreApp(),
                    "No se pudo abrir el navegador web."
            );
        }
    }

    private static LaunchResult launchMediaPlayer(Context context) {
        PackageManager pm = context.getPackageManager();

        // Intento principal: selector estándar de aplicación de música
        Intent musicIntent = Intent.makeMainSelectorActivity(
                Intent.ACTION_MAIN,
                Intent.CATEGORY_APP_MUSIC
        );
        musicIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);

        if (musicIntent.resolveActivity(pm) != null) {
            try {
                context.startActivity(musicIntent);
                return new LaunchResult(true, Eje.Z.getNombreApp(), "Abriendo reproductor multimedia.");
            } catch (ActivityNotFoundException ignored) {
                // Continuar con el intent de respaldo
            }
        }

        // Respaldo 1: acción clásica de reproductor de música
        @SuppressWarnings("deprecation")
        Intent legacyMusicIntent = new Intent(MediaStore.INTENT_ACTION_MUSIC_PLAYER);
        legacyMusicIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        if (legacyMusicIntent.resolveActivity(pm) != null) {
            try {
                context.startActivity(legacyMusicIntent);
                return new LaunchResult(true, Eje.Z.getNombreApp(), "Abriendo reproductor multimedia.");
            } catch (ActivityNotFoundException ignored) {
                // Continuar con el segundo respaldo
            }
        }

        // Respaldo 2: selector compatible con archivos de audio
        Intent audioViewIntent = new Intent(Intent.ACTION_VIEW);
        audioViewIntent.setType("audio/*");
        audioViewIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        if (audioViewIntent.resolveActivity(pm) != null) {
            try {
                context.startActivity(Intent.createChooser(audioViewIntent, "Seleccionar reproductor"));
                return new LaunchResult(true, Eje.Z.getNombreApp(), "Abriendo reproductor multimedia.");
            } catch (ActivityNotFoundException ignored) {
                // Sin aplicaciones compatibles
            }
        }

        return new LaunchResult(
                false,
                Eje.Z.getNombreApp(),
                "No se encontró un reproductor multimedia compatible."
        );
    }
}
