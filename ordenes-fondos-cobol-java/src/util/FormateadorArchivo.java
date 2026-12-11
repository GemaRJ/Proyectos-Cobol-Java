package util;

import model.OrdenFondo;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Locale;

public class FormateadorArchivo {

    public void escribirOrdenes(Path rutaArchivo, List<OrdenFondo> ordenes) throws IOException {
        List<String> lineas = ordenes.stream()
                .map(orden -> String.format(Locale.US, "%s;%s;%s;%.2f;%.2f",
                        orden.getIdOrden(),
                        orden.getCodigoFondo(),
                        orden.getTipoOperacion(),
                        orden.getParticipaciones(),
                        orden.getValorLiquidativo()))
                .toList();

        Files.write(rutaArchivo, lineas, StandardCharsets.UTF_8);
    }

    public List<String> leerLineas(Path rutaArchivo) throws IOException {
        return Files.readAllLines(rutaArchivo, StandardCharsets.UTF_8);
    }
}