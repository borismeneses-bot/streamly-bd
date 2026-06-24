--------------------------------------------------------------------------------
-- DATOS DE EJEMPLO (INSERTS)
-- Permiten probar el sistema y mostrar la pagina web con informacion real
-- de la base de datos. El contenido (titulos, descripciones) es ficticio /
-- generico, creado solo con fines academicos para esta practica.
--------------------------------------------------------------------------------

-- 1. CLIENTE
INSERT INTO CLIENTE (nombres, apellidos, correo, contrasena, estado_cuenta) VALUES
('Rodrigo', 'Quispe', 'rodrigo.quispe@correo.com', 'hash_pass_1', 'ACTIVO');
INSERT INTO CLIENTE (nombres, apellidos, correo, contrasena, estado_cuenta) VALUES
('Valeria', 'Mamani', 'valeria.mamani@correo.com', 'hash_pass_2', 'ACTIVO');
INSERT INTO CLIENTE (nombres, apellidos, correo, contrasena, estado_cuenta) VALUES
('Diego', 'Flores', 'diego.flores@correo.com', 'hash_pass_3', 'SUSPENDIDO');
INSERT INTO CLIENTE (nombres, apellidos, correo, contrasena, estado_cuenta) VALUES
('Camila', 'Torres', 'camila.torres@correo.com', 'hash_pass_4', 'ACTIVO');

-- 2. PLAN
INSERT INTO PLAN (nombre_plan, precio, cantidad_pantallas, calidad_video) VALUES
('Basico', 19.90, 1, 'SD');
INSERT INTO PLAN (nombre_plan, precio, cantidad_pantallas, calidad_video) VALUES
('Estandar', 29.90, 2, 'HD');
INSERT INTO PLAN (nombre_plan, precio, cantidad_pantallas, calidad_video) VALUES
('Premium', 39.90, 4, 'UHD-4K');

-- 3. ADMINISTRADOR
INSERT INTO ADMINISTRADOR (nombres, apellidos, correo, contrasena, cargo) VALUES
('Lucia', 'Gomez', 'lucia.gomez@plataforma.com', 'hash_admin_1', 'Gestor de Contenido');
INSERT INTO ADMINISTRADOR (nombres, apellidos, correo, contrasena, cargo) VALUES
('Marco', 'Salas', 'marco.salas@plataforma.com', 'hash_admin_2', 'Administrador de Catalogo');

-- 4. CATEGORIA
INSERT INTO CATEGORIA (nombre_categoria) VALUES ('Accion');
INSERT INTO CATEGORIA (nombre_categoria) VALUES ('Drama');
INSERT INTO CATEGORIA (nombre_categoria) VALUES ('Comedia');
INSERT INTO CATEGORIA (nombre_categoria) VALUES ('Ciencia Ficcion');
INSERT INTO CATEGORIA (nombre_categoria) VALUES ('Documental');

-- 5. CONTENIDO
INSERT INTO CONTENIDO (titulo, descripcion, anio_lanzamiento, duracion, clasificacion, id_administrador) VALUES
('Horizonte Perdido', 'Un grupo de exploradores descubre una ciudad olvidada en la selva.', 2022, 118, '+12', 1);
INSERT INTO CONTENIDO (titulo, descripcion, anio_lanzamiento, duracion, clasificacion, id_administrador) VALUES
('Codigo Nocturno', 'Un hacker debe detener un ataque informatico antes del amanecer.', 2023, 102, '+16', 1);
INSERT INTO CONTENIDO (titulo, descripcion, anio_lanzamiento, duracion, clasificacion, id_administrador) VALUES
('Risas en Cadena', 'Tres amigos viven enredos comicos al heredar un restaurante en quiebra.', 2021, 95, 'TODOS', 2);
INSERT INTO CONTENIDO (titulo, descripcion, anio_lanzamiento, duracion, clasificacion, id_administrador) VALUES
('Mundo Paralelo', 'Una cientifica descubre un portal a una dimension alterna.', 2024, 130, '+14', 2);
INSERT INTO CONTENIDO (titulo, descripcion, anio_lanzamiento, duracion, clasificacion, id_administrador) VALUES
('Voces del Oceano', 'Documental sobre la vida marina en las profundidades del Pacifico.', 2020, 75, 'TODOS', 1);

-- 6. SUSCRIPCION
INSERT INTO SUSCRIPCION (id_cliente, id_plan, fecha_inicio, estado) VALUES
(1, 3, DATE '2025-01-10', 'ACTIVA');
INSERT INTO SUSCRIPCION (id_cliente, id_plan, fecha_inicio, estado) VALUES
(2, 2, DATE '2025-03-05', 'ACTIVA');
INSERT INTO SUSCRIPCION (id_cliente, id_plan, fecha_inicio, fecha_fin, estado) VALUES
(3, 1, DATE '2024-11-01', DATE '2025-02-01', 'VENCIDA');
INSERT INTO SUSCRIPCION (id_cliente, id_plan, fecha_inicio, estado) VALUES
(4, 3, DATE '2025-05-20', 'ACTIVA');

-- 7. HISTORIAL
INSERT INTO HISTORIAL (id_cliente, id_contenido, progreso) VALUES (1, 1, 118);
INSERT INTO HISTORIAL (id_cliente, id_contenido, progreso) VALUES (1, 4, 45);
INSERT INTO HISTORIAL (id_cliente, id_contenido, progreso) VALUES (2, 3, 95);
INSERT INTO HISTORIAL (id_cliente, id_contenido, progreso) VALUES (4, 2, 60);
INSERT INTO HISTORIAL (id_cliente, id_contenido, progreso) VALUES (4, 5, 75);

-- 8. CONTENIDO_CATEGORIA
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (1, 1); -- Horizonte Perdido - Accion
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (2, 1); -- Codigo Nocturno - Accion
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (2, 4); -- Codigo Nocturno - Ciencia Ficcion
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (3, 3); -- Risas en Cadena - Comedia
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (4, 4); -- Mundo Paralelo - Ciencia Ficcion
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (4, 2); -- Mundo Paralelo - Drama
INSERT INTO CONTENIDO_CATEGORIA (id_contenido, id_categoria) VALUES (5, 5); -- Voces del Oceano - Documental

-- 9. DISPOSITIVO
INSERT INTO DISPOSITIVO (id_cliente, tipo_dispositivo, nombre_dispositivo) VALUES
(1, 'TV', 'Smart TV Sala');
INSERT INTO DISPOSITIVO (id_cliente, tipo_dispositivo, nombre_dispositivo) VALUES
(1, 'MOVIL', 'Celular de Rodrigo');
INSERT INTO DISPOSITIVO (id_cliente, tipo_dispositivo, nombre_dispositivo) VALUES
(2, 'LAPTOP', 'Laptop Valeria');
INSERT INTO DISPOSITIVO (id_cliente, tipo_dispositivo, nombre_dispositivo) VALUES
(4, 'TABLET', 'Tablet Camila');

-- 10. PAGO
INSERT INTO PAGO (id_suscripcion, monto, fecha_pago, metodo_pago, estado_pago) VALUES
(1, 39.90, DATE '2025-01-10', 'TARJETA', 'PAGADO');
INSERT INTO PAGO (id_suscripcion, monto, fecha_pago, metodo_pago, estado_pago) VALUES
(2, 29.90, DATE '2025-03-05', 'PAYPAL', 'PAGADO');
INSERT INTO PAGO (id_suscripcion, monto, fecha_pago, metodo_pago, estado_pago) VALUES
(3, 19.90, DATE '2024-11-01', 'TARJETA', 'PAGADO');
INSERT INTO PAGO (id_suscripcion, monto, fecha_pago, metodo_pago, estado_pago) VALUES
(4, 39.90, DATE '2025-05-20', 'TRANSFERENCIA', 'PAGADO');

COMMIT;
