package model;

public class OrdenFondo {
    private  String idOrden;
    private String codigoFondo;
    private String tipoOperacion;
    private double participaciones;
    private  double valorLiquidativo;

    public OrdenFondo(String idOrden, String codigoFondo, String tipoOperacion, double participaciones, double valorLiquidativo) {
        this.idOrden = idOrden;
        this.codigoFondo = codigoFondo;
        this.tipoOperacion = tipoOperacion;
        this.participaciones = participaciones;
        this.valorLiquidativo = valorLiquidativo;
    }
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

    public double getParticipaciones() {
        return participaciones;
    }

    public void setParticipaciones(double participaciones) {
        this.participaciones = participaciones;
    }

    public double getValorLiquidativo() {
        return valorLiquidativo;
    }

    public void setValorLiquidativo(double valorLiquidativo) {
        this.valorLiquidativo = valorLiquidativo;
    }

    public String getTipoOperacion() {
        return tipoOperacion;
    }

    public void setTipoOperacion(String tipoOperacion) {
        this.tipoOperacion = tipoOperacion;
    }
}