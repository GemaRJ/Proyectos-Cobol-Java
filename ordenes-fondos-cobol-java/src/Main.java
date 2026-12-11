import model.OrdenFondo;
import service.GestorFondosCobol;

import java.util.List;

public class Main {
    public static void main(String[] args) throws Exception {
        List<OrdenFondo> ordenes = List.of(
                new OrdenFondo("ORD001", "FONDO-INT-01", "COMPRA", 10.50, 20.00),
                new OrdenFondo("ORD002", "FONDO-EUR-02", "VENTA", 5.00, 35.40),
                new OrdenFondo("ORD003", "FONDO-INT-01", "COMPRA", 0.00, 20.00)
        );

        GestorFondosCobol gestor = new GestorFondosCobol("cobol/calculo_fondos.exe");
        gestor.procesarOrdenes(ordenes);
    }
}
