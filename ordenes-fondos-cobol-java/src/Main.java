import model.OrdenFondo;
import service.GestorFondosCobol;

import java.math.BigDecimal;
import java.util.List;

// Punto de entrada de mi proceso batch Java -> COBOL
public class Main {
    public static void main(String[] args) throws Exception {
        // Paso los números con BigDecimal entre comillas (como String) en lugar de double
        // para no arrastrar imprecisiones decimales antes de que los valide COBOL
        List<OrdenFondo> ordenes = List.of(
                // Mis 3 órdenes iniciales (compra válida, venta válida y participaciones a cero)
                new OrdenFondo("ORD001", "FONDO-INT-01", "COMPRA", new BigDecimal("10.50"), new BigDecimal("20.00")),
                new OrdenFondo("ORD002", "FONDO-EUR-02", "VENTA", new BigDecimal("5.00"), new BigDecimal("35.40")),
                new OrdenFondo("ORD003", "FONDO-INT-01", "COMPRA", new BigDecimal("0.00"), new BigDecimal("20.00")),

                // Añado 3 casos límite para probar negativos, una operación no permitida y más de 2 decimales
                new OrdenFondo("ORD004", "FONDO-EUR-02", "VENTA", new BigDecimal("-5.00"), new BigDecimal("35.40")),
                new OrdenFondo("ORD005", "FONDO-INT-01", "TRASPASO", new BigDecimal("10.00"), new BigDecimal("20.00")),
                new OrdenFondo("ORD006", "FONDO-INT-01", "COMPRA", new BigDecimal("12.3456"), new BigDecimal("20.00"))
        );

        // Lanzo el gestor indicando la ruta de mi ejecutable compilado de COBOL
        GestorFondosCobol gestor = new GestorFondosCobol("cobol/calculo_fondos.exe");
        gestor.procesarOrdenes(ordenes);
    }
}