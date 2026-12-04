package com.girocontrol.app.data;

/**
 * Modelo que representa una acción ejecutada por el giroscopio y registrada en el historial.
 */
public class AccionHistorial {

    private final long id;
    private final String fecha;
    private final String hora;
    private final String eje;
    private final String aplicacion;

    public AccionHistorial(long id, String fecha, String hora, String eje, String aplicacion) {
        this.id = id;
        this.fecha = fecha;
        this.hora = hora;
        this.eje = eje;
        this.aplicacion = aplicacion;
    }

    public long getId() {
        return id;
    }

    public String getFecha() {
        return fecha;
    }

    public String getHora() {
        return hora;
    }

    public String getEje() {
        return eje;
    }

    public String getAplicacion() {
        return aplicacion;
    }
}
