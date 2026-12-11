package service;

import model.OrdenFondo;
import util.FormateadorArchivo;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Map;

public class GestorFondosCobol {
    private Path carpetaData = Paths.get("data");
    private Path archivoEntrada = carpetaData.resolve("ordenes_entrada.txt");
    private Path archivoSalida = carpetaData.resolve("ordenes_salida.txt");
    private FormateadorArchivo formateador = new FormateadorArchivo();
    private String ejecutableCobol;

    public GestorFondosCobol(String ejecutableCobol) {
        this.ejecutableCobol = ejecutableCobol;
    }

    public void procesarOrdenes(List<OrdenFondo> ordenes) throws Exception {
        Files.createDirectories(carpetaData);
        formateador.escribirOrdenes(archivoEntrada, ordenes);

        ProcessBuilder pb = new ProcessBuilder(ejecutableCobol);

        String cobolBin = System.getenv("GNUCOBOL_BIN");
        if (cobolBin != null && !cobolBin.isBlank()) {
            Map<String, String> env = pb.environment();
            String currentPath = env.getOrDefault("Path", env.getOrDefault("PATH", ""));
            env.put("Path", cobolBin + ";" + currentPath);
        }

        pb.inheritIO();
        int codigoSalida = pb.start().waitFor();

        if (codigoSalida != 0) {
            throw new IllegalStateException("COBOL terminó con código: " + codigoSalida);
        }

        if (Files.exists(archivoSalida)) {
            System.out.println("\n--- RESULTADO DE ÓRDENES DE FONDOS ---");
            for (String linea : formateador.leerLineas(archivoSalida)) {
                System.out.println(linea);
            }
        }
    }
}