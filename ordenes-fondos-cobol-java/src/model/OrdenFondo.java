package model;

import java.math.BigDecimal;

// Uso BigDecimal en lugar de double para no perder decimales antes de pasárselos a COBOL
public class OrdenFondo {
    private String idOrden;
    private String codigoFondo;
    private String tipoOperacion;
    private BigDecimal participaciones;
    private BigDecimal valorLiquidativo;

    public OrdenFondo(String idOrden, String codigoFondo, String tipoOperacion,
                      BigDecimal participaciones, BigDecimal valorLiquidativo) {
        this.idOrden = idOrden;
        this.codigoFondo = codigoFondo;
        this.tipoOperacion = tipoOperacion;
        this.participaciones = participaciones;
        this.valorLiquidativo = valorLiquidativo;
    }

    // Mantengo el constructor vacío por si necesito crear el objeto antes de rellenarlo
    public OrdenFondo() {
    }

    public String getIdOrden() {
        return idOrden;
    }

    public void setIdOrden(String idOrden) {
        this.idOrden = idOrden;
    }

    public String getCodigoFondo() {
        return codigoFondo;
    }

    public void setCodigoFondo(String codigoFondo) {
        this.codigoFondo = codigoFondo;
    }

    public BigDecimal getParticipaciones() {
        return participaciones;
    }

    public void setParticipaciones(BigDecimal participaciones) {
        this.participaciones = participaciones;
    }

    public BigDecimal getValorLiquidativo() {
        return valorLiquidativo;
    }

    public void setValorLiquidativo(BigDecimal valorLiquidativo) {
        this.valorLiquidativo = valorLiquidativo;
    }

    public String getTipoOperacion() {
        return tipoOperacion;
    }

    public void setTipoOperacion(String tipoOperacion) {
        this.tipoOperacion = tipoOperacion;
    }
}