package com.girocontrol.app.data;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

/**
 * Gestor SQLite para almacenar y consultar el historial de acciones ejecutadas.
 */
public class HistorialDbHelper extends SQLiteOpenHelper {

    private static final String DATABASE_NAME = "girocontrol_historial.db";
    private static final int DATABASE_VERSION = 1;

    private static final String TABLE_HISTORIAL = "historial";
    private static final String COL_ID = "id";
    private static final String COL_FECHA = "fecha";
    private static final String COL_HORA = "hora";
    private static final String COL_EJE = "eje";
    private static final String COL_APLICACION = "aplicacion";

    public HistorialDbHelper(Context context) {
        super(context, DATABASE_NAME, null, DATABASE_VERSION);
    }

    @Override
    public void onCreate(SQLiteDatabase db) {
        String createTable = "CREATE TABLE " + TABLE_HISTORIAL + " ("
                + COL_ID + " INTEGER PRIMARY KEY AUTOINCREMENT, "
                + COL_FECHA + " TEXT NOT NULL, "
                + COL_HORA + " TEXT NOT NULL, "
                + COL_EJE + " TEXT NOT NULL, "
                + COL_APLICACION + " TEXT NOT NULL)";
        db.execSQL(createTable);
    }

    @Override
    public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
        db.execSQL("DROP TABLE IF EXISTS " + TABLE_HISTORIAL);
        onCreate(db);
    }

    /**
     * Registra una nueva acción con la fecha y hora actuales del sistema.
     */
    public long insertarAccion(String eje, String aplicacion) {
        Date ahora = new Date();
        String fecha = new SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(ahora);
        String hora = new SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(ahora);

        SQLiteDatabase db = getWritableDatabase();
        ContentValues values = new ContentValues();
        values.put(COL_FECHA, fecha);
        values.put(COL_HORA, hora);
        values.put(COL_EJE, eje);
        values.put(COL_APLICACION, aplicacion);

        return db.insert(TABLE_HISTORIAL, null, values);
    }

    /**
     * Obtiene todas las acciones registradas ordenadas de la más reciente a la más antigua.
     */
    public List<AccionHistorial> obtenerTodo() {
        List<AccionHistorial> lista = new ArrayList<>();
        SQLiteDatabase db = getReadableDatabase();

        Cursor cursor = db.query(
                TABLE_HISTORIAL,
                new String[]{COL_ID, COL_FECHA, COL_HORA, COL_EJE, COL_APLICACION},
                null,
                null,
                null,
                null,
                COL_ID + " DESC"
        );

        try {
            while (cursor.moveToNext()) {
                long id = cursor.getLong(cursor.getColumnIndexOrThrow(COL_ID));
                String fecha = cursor.getString(cursor.getColumnIndexOrThrow(COL_FECHA));
                String hora = cursor.getString(cursor.getColumnIndexOrThrow(COL_HORA));
                String eje = cursor.getString(cursor.getColumnIndexOrThrow(COL_EJE));
                String app = cursor.getString(cursor.getColumnIndexOrThrow(COL_APLICACION));
                lista.add(new AccionHistorial(id, fecha, hora, eje, app));
            }
        } finally {
            cursor.close();
        }

        return lista;
    }

    /**
     * Elimina todos los registros del historial.
     */
    public void limpiarHistorial() {
        SQLiteDatabase db = getWritableDatabase();
        db.delete(TABLE_HISTORIAL, null, null);
    }
}
