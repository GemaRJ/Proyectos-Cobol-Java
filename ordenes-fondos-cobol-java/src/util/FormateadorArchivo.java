package util;

import model.OrdenFondo;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class FormateadorArchivo {

    // Escribo cada orden separada por ";" usando toPlainString() para no redondear en Java
    public void escribirOrdenes(Path rutaArchivo, List<OrdenFondo> ordenes) throws IOException {
        List<String> lineas = ordenes.stream()
                .map(orden -> String.join(";",
                        orden.getIdOrden(),
                        orden.getCodigoFondo(),
                        orden.getTipoOperacion(),
                        orden.getParticipaciones().toPlainString(),
                        orden.getValorLiquidativo().toPlainString()))
                .toList();

        Files.write(rutaArchivo, lineas, StandardCharsets.UTF_8);
    }

    // Leo el fichero de salida que me deja generado el ejecutable de COBOL
    public List<String> leerLineas(Path rutaArchivo) throws IOException {
        return Files.readAllLines(rutaArchivo, StandardCharsets.UTF_8);
    }
}