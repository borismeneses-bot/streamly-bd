--------------------------------------------------------------------------------
-- VISTAS, INDICES Y CONSULTAS DE APOYO
-- Complementan el modelo con elementos que demuestran dominio de Oracle SQL
-- (igual que en las practicas de Views/Indexes/Sequences del curso).
--------------------------------------------------------------------------------

-- INDICES: aceleran las busquedas mas frecuentes de la aplicacion web.
CREATE INDEX idx_historial_cliente   ON HISTORIAL (id_cliente);
CREATE INDEX idx_historial_contenido ON HISTORIAL (id_contenido);
CREATE INDEX idx_suscripcion_cliente ON SUSCRIPCION (id_cliente);
CREATE INDEX idx_contenido_anio      ON CONTENIDO (anio_lanzamiento);
CREATE INDEX idx_pago_suscripcion    ON PAGO (id_suscripcion);

--------------------------------------------------------------------------------
-- VISTA 1: Catalogo de contenido con sus categorias (la usa la pagina web
-- para pintar la fila de "carteleras" tipo Netflix).
--------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_catalogo AS
SELECT
    c.id_contenido,
    c.titulo,
    c.descripcion,
    c.anio_lanzamiento,
    c.duracion,
    c.clasificacion,
    LISTAGG(cat.nombre_categoria, ', ') WITHIN GROUP (ORDER BY cat.nombre_categoria) AS categorias
FROM CONTENIDO c
LEFT JOIN CONTENIDO_CATEGORIA cc ON cc.id_contenido = c.id_contenido
LEFT JOIN CATEGORIA cat ON cat.id_categoria = cc.id_categoria
GROUP BY c.id_contenido, c.titulo, c.descripcion, c.anio_lanzamiento, c.duracion, c.clasificacion;

--------------------------------------------------------------------------------
-- VISTA 2: Estado de suscripcion y plan por cliente (panel de cuenta del usuario).
--------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_cliente_suscripcion AS
SELECT
    cl.id_cliente,
    cl.nombres,
    cl.apellidos,
    cl.correo,
    p.nombre_plan,
    p.precio,
    s.estado     AS estado_suscripcion,
    s.fecha_inicio,
    s.fecha_fin
FROM CLIENTE cl
JOIN SUSCRIPCION s ON s.id_cliente = cl.id_cliente
JOIN PLAN p ON p.id_plan = s.id_plan;

--------------------------------------------------------------------------------
-- VISTA 3: Historial de visualizacion legible (para la pagina "Mi lista"/"Seguir viendo").
--------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_historial_cliente AS
SELECT
    h.id_historial,
    cl.id_cliente,
    cl.nombres || ' ' || cl.apellidos AS cliente,
    co.titulo,
    h.fecha_visualizacion,
    h.progreso,
    co.duracion,
    ROUND((h.progreso / co.duracion) * 100, 1) AS porcentaje_visto
FROM HISTORIAL h
JOIN CLIENTE cl ON cl.id_cliente = h.id_cliente
JOIN CONTENIDO co ON co.id_contenido = h.id_contenido;

--------------------------------------------------------------------------------
-- CONSULTAS DE EJEMPLO (utiles para la presentacion / preguntas del jurado)
--------------------------------------------------------------------------------

-- a) Contenido mas visto (ranking por numero de reproducciones)
-- SELECT co.titulo, COUNT(*) AS veces_visto
-- FROM HISTORIAL h JOIN CONTENIDO co ON co.id_contenido = h.id_contenido
-- GROUP BY co.titulo
-- ORDER BY veces_visto DESC;

-- b) Ingresos totales recaudados por plan
-- SELECT p.nombre_plan, SUM(pa.monto) AS total_recaudado
-- FROM PAGO pa
-- JOIN SUSCRIPCION s ON s.id_suscripcion = pa.id_suscripcion
-- JOIN PLAN p ON p.id_plan = s.id_plan
-- GROUP BY p.nombre_plan
-- ORDER BY total_recaudado DESC;

-- c) Clientes con mas de un dispositivo vinculado
-- SELECT cl.nombres, cl.apellidos, COUNT(*) AS num_dispositivos
-- FROM DISPOSITIVO d JOIN CLIENTE cl ON cl.id_cliente = d.id_cliente
-- GROUP BY cl.nombres, cl.apellidos
-- HAVING COUNT(*) > 1;

COMMIT;
