SELECT
    TO_CHAR(c.numrun, 'FM99G999G999G999') || '-' || c.dvrun AS "RUT_CLIENTE",
    INITCAP(c.pnombre || ' ' || c.appaterno)               AS "NOMBRE_CLIENTE",
    UPPER(p.nombre_prof_ofic)                              AS "PROFESION_CLIENTE",
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY')             AS "FECHA_INSCRIPCION",
    c.direccion                                            AS "DIRECCION_CLIENTE"
FROM
    CLIENTE c
    JOIN PROFESION_OFICIO p
        ON p.cod_prof_ofic = c.cod_prof_ofic
    JOIN TIPO_CLIENTE tc
        ON tc.cod_tipo_cliente = c.cod_tipo_cliente
WHERE
    UPPER(tc.nombre_tipo_cliente) = 'TRABAJADORES DEPENDIENTES'
    AND UPPER(p.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
    AND EXTRACT(YEAR FROM c.fecha_inscripcion) >
        (
            SELECT
                ROUND(AVG(EXTRACT(YEAR FROM c2.fecha_inscripcion)))
            FROM
                CLIENTE c2
        )
ORDER BY
    c.numrun ASC;


CREATE TABLE CLIENTES_CUPOS_COMPRA AS
SELECT
    TO_CHAR(c.numrun, 'FM99G999G999G999') || '-' || c.dvrun AS "RUT_CLIENTE",
    TRUNC(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS "EDAD",
    TO_CHAR(t.cupo_disp_compra, '$999G999G990')              AS "CUPO_DISPONIBLE_COMPRA",
    UPPER(tc.nombre_tipo_cliente)                            AS "TIPO_CLIENTE"
FROM
    CLIENTE c
    JOIN TARJETA_CLIENTE t
        ON t.numrun = c.numrun
    JOIN TIPO_CLIENTE tc
        ON tc.cod_tipo_cliente = c.cod_tipo_cliente
WHERE
    t.cupo_disp_compra >=
        (
            SELECT
                MAX(t2.cupo_disp_compra)
            FROM
                TARJETA_CLIENTE t2
            WHERE
                EXTRACT(YEAR FROM t2.fecha_solic_tarjeta) =
                    EXTRACT(YEAR FROM SYSDATE) - 1
        )
ORDER BY
    TRUNC(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) ASC;


SELECT
    *
FROM
    CLIENTES_CUPOS_COMPRA
ORDER BY
    "EDAD" ASC;
