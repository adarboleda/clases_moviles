package com.girocontrol.app.data;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import com.girocontrol.app.R;

import java.util.ArrayList;
import java.util.List;

/**
 * Adaptador para mostrar las acciones registradas en el RecyclerView de Historial.
 */
public class HistorialAdapter extends RecyclerView.Adapter<HistorialAdapter.ViewHolder> {

    private final List<AccionHistorial> items = new ArrayList<>();

    public void setItems(List<AccionHistorial> nuevosItems) {
        items.clear();
        items.addAll(nuevosItems);
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext())
                .inflate(R.layout.item_historial, parent, false);
        return new ViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
        AccionHistorial item = items.get(position);
        holder.tvApp.setText(item.getAplicacion());
        holder.tvEje.setText(item.getEje());
        holder.tvFechaHora.setText(item.getFecha() + " • " + item.getHora());
    }

    @Override
    public int getItemCount() {
        return items.size();
    }

    static class ViewHolder extends RecyclerView.ViewHolder {
        final TextView tvApp;
        final TextView tvEje;
        final TextView tvFechaHora;

        ViewHolder(@NonNull View itemView) {
            super(itemView);
            tvApp = itemView.findViewById(R.id.tv_item_app);
            tvEje = itemView.findViewById(R.id.tv_item_eje);
            tvFechaHora = itemView.findViewById(R.id.tv_item_fecha_hora);
        }
    }
}
