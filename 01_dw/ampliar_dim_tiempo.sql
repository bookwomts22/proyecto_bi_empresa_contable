INSERT IGNORE INTO datahouse.dim_tiempo
(
id_tiempo,
fecha,
anio,
mes,
nombre_mes,
trimestre,
dia,
dia_semana,
es_fin_mes,
gestion_fiscal
)
WITH RECURSIVE fechas AS
(
    SELECT DATE('2000-01-01') fecha

    UNION ALL

    SELECT DATE_ADD(fecha, INTERVAL 1 DAY)
    FROM fechas
    WHERE fecha < '2032-12-31'
)

SELECT
CAST(DATE_FORMAT(fecha,'%Y%m%d') AS UNSIGNED),
fecha,
YEAR(fecha),
MONTH(fecha),
ELT(
MONTH(fecha),
'Enero','Febrero','Marzo','Abril',
'Mayo','Junio','Julio','Agosto',
'Septiembre','Octubre','Noviembre','Diciembre'
),
QUARTER(fecha),
DAY(fecha),
DAYNAME(fecha),
IF(fecha=LAST_DAY(fecha),1,0),
YEAR(fecha)

FROM fechas;