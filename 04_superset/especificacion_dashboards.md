# Especificación de Dashboards — Apache Superset

Conexión de base de datos en Superset: **DW Contable** (Postgres del Data
Warehouse) y, opcionalmente, **Lakehouse Gold** (DuckDB/Trino) como fuente
alterna sobre los mismos datasets virtuales (`vw_ss_*`).

Filtros globales (Dashboard Filter — aplican a todos los charts vía
`Filter Box` / `Native Filters`): **Empresa**, **Gestión (año)**, **Mes**,
**Responsable**.

---
## Dashboard 1 — "Panel Ejecutivo de la Firma"
Audiencia: gerencia. Objetivo: visión consolidada de todas las empresas clientes.

| # | Chart | Tipo | Dataset | Métrica / Dimensión |
|---|---|---|---|---|
| 1 | Ventas totales del mes vs mes anterior | Big Number con tendencia | vw_ss_ventas_mensuales | SUM(venta_total), comparación temporal |
| 2 | Evolución mensual de ventas y compras | Línea (dos series) | vw_ss_ventas_mensuales + vw_ss_compras_mensuales | mes/año en X |
| 3 | Top 10 clientes por facturación | Barras horizontales | vw_ss_top_clientes | total_facturado |
| 4 | Cartera de empresas por estado | Pie / Donut | dw.dim_empresa | estado |
| 5 | Mapa de calor de facturación por empresa x mes | Heatmap | vw_ss_ventas_mensuales | empresa x mes |
| 6 | Margen bruto (ventas−compras) por empresa | Tabla con barras de datos | vw_ss_liquidacion_fiscal | margen_bruto |

## Dashboard 2 — "Panel Tributario (IVA / IT / IUE)"
Audiencia: analistas contables y gerencia fiscal.

| # | Chart | Tipo | Dataset | Métrica |
|---|---|---|---|---|
| 1 | IVA determinado por mes | Barras apiladas | vw_ss_liquidacion_fiscal | SUM(iva) por mes |
| 2 | IT determinado por mes | Barras | vw_ss_liquidacion_fiscal | SUM(it) |
| 3 | Saldo a favor del fisco (IUE) por empresa | Tabla condicional (semáforo) | vw_ss_liquidacion_fiscal | saldo_iue |
| 4 | Comisión de la firma por empresa/mes | Barras | vw_ss_liquidacion_fiscal | comision |
| 5 | Comparativo ventas declaradas vs compras declaradas | Barras agrupadas | vw_ss_liquidacion_fiscal | total_ventas, total_compras |

## Dashboard 3 — "Panel Operativo / SLA de Cierre"
Audiencia: jefatura de operaciones (control de calidad interno).

| # | Chart | Tipo | Dataset | Métrica |
|---|---|---|---|---|
| 1 | % de cierres aprobados a tiempo (SLA ≤5 días) | Gauge | vw_ss_control_sla | AVG(dias_para_aprobacion) |
| 2 | Registros pendientes de aprobación (>5 días) | Tabla con alerta roja | vw_control_pendientes (vista origen) | dias_pendiente |
| 3 | Cierres por estado (borrador/enviado/aprobado/rechazado) | Barras apiladas por responsable | vw_ss_control_sla | count(estado) |
| 4 | Tasa de rechazo por analista | Barras horizontales | vw_ss_control_sla | AVG(fue_rechazado_alguna_vez) |
| 5 | Tendencia de tiempo de aprobación (línea) | Línea | vw_ss_control_sla | AVG(dias_para_aprobacion) por mes |

## Dashboard 4 — "Activos Fijos"
| # | Chart | Tipo | Dataset |
|---|---|---|---|
| 1 | Valor neto de activos por empresa | Treemap | vw_ss_activos_fijos |
| 2 | Depreciación acumulada por clase de activo | Barras | vw_ss_activos_fijos |

---
## Buenas prácticas aplicadas
- **Row Level Security (RLS)** en Superset: regla `empresa_id IN (...)` para
  que cada cliente de la firma (si tuviera acceso de solo-lectura a su propio
  dashboard) vea únicamente sus datos.
- **Caché de resultados**: Redis como `results backend`, TTL de 1 hora
  (coincide con la frecuencia de refresco de hechos vía n8n).
- **Alertas y Reportes nativos de Superset**: alerta automática si
  `saldo_iva < 0` o si `dias_pendiente > 10`, enviada por correo/Slack —
  complementa (no reemplaza) las alertas por Kafka/n8n de más bajo nivel.
- **Certificación de datasets**: los datasets `vw_ss_*` se marcan como
  "Certified" una vez validados por el equipo contable, para diferenciarlos
  de exploraciones ad-hoc.
