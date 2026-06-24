--------------------------------------------------------------------------------
-- PROYECTO FINAL DE BASE DE DATOS
-- Sistema tipo Netflix: plataforma de streaming de contenido digital
-- Motor: Oracle Database
-- Curso: Base de Datos
-- Instituto: TECSUP Arequipa
--------------------------------------------------------------------------------
-- Este script crea las 10 tablas del modelo relacional, normalizadas hasta
-- la Tercera Forma Normal (3FN), con sus claves primarias (PK), claves
-- foraneas (FK) y restricciones de integridad (CHECK, NOT NULL, UNIQUE).
--
-- Orden de creacion: primero los catalogos/entidades independientes,
-- despues las entidades que dependen de ellas mediante FK.
--------------------------------------------------------------------------------

-- Si se necesita reiniciar el esquema durante las pruebas, descomentar:
-- DROP TABLE PAGO CASCADE CONSTRAINTS;
-- DROP TABLE CONTENIDO_CATEGORIA CASCADE CONSTRAINTS;
-- DROP TABLE DISPOSITIVO CASCADE CONSTRAINTS;
-- DROP TABLE HISTORIAL CASCADE CONSTRAINTS;
-- DROP TABLE SUSCRIPCION CASCADE CONSTRAINTS;
-- DROP TABLE CONTENIDO CASCADE CONSTRAINTS;
-- DROP TABLE CATEGORIA CASCADE CONSTRAINTS;
-- DROP TABLE ADMINISTRADOR CASCADE CONSTRAINTS;
-- DROP TABLE PLAN CASCADE CONSTRAINTS;
-- DROP TABLE CLIENTE CASCADE CONSTRAINTS;

--------------------------------------------------------------------------------
-- 1. CLIENTE
-- Entidad central: representa a los usuarios que se registran en la plataforma.
--------------------------------------------------------------------------------
CREATE TABLE CLIENTE (
    id_cliente      NUMBER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombres         VARCHAR2(60)   NOT NULL,
    apellidos       VARCHAR2(60)   NOT NULL,
    correo          VARCHAR2(100)  NOT NULL,
    contrasena      VARCHAR2(200)  NOT NULL,
    fecha_registro  DATE           DEFAULT SYSDATE NOT NULL,
    estado_cuenta   VARCHAR2(15)   DEFAULT 'ACTIVO' NOT NULL,
    CONSTRAINT uq_cliente_correo UNIQUE (correo),
    CONSTRAINT ck_cliente_estado CHECK (estado_cuenta IN ('ACTIVO','SUSPENDIDO','CANCELADO'))
);

--------------------------------------------------------------------------------
-- 2. PLAN
-- Catalogo de planes de suscripcion disponibles (Basico, Estandar, Premium).
--------------------------------------------------------------------------------
CREATE TABLE PLAN (
    id_plan           NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_plan       VARCHAR2(40)  NOT NULL,
    precio            NUMBER(6,2)   NOT NULL,
    cantidad_pantallas NUMBER(2)    NOT NULL,
    calidad_video     VARCHAR2(15)  NOT NULL,
    CONSTRAINT uq_plan_nombre UNIQUE (nombre_plan),
    CONSTRAINT ck_plan_precio CHECK (precio >= 0),
    CONSTRAINT ck_plan_pantallas CHECK (cantidad_pantallas BETWEEN 1 AND 6)
);

--------------------------------------------------------------------------------
-- 3. ADMINISTRADOR
-- Personal interno que gestiona el catalogo de contenido de la plataforma.
--------------------------------------------------------------------------------
CREATE TABLE ADMINISTRADOR (
    id_administrador  NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombres            VARCHAR2(60)  NOT NULL,
    apellidos          VARCHAR2(60)  NOT NULL,
    correo             VARCHAR2(100) NOT NULL,
    contrasena         VARCHAR2(200) NOT NULL,
    cargo              VARCHAR2(40)  NOT NULL,
    CONSTRAINT uq_admin_correo UNIQUE (correo)
);

--------------------------------------------------------------------------------
-- 4. CATEGORIA
-- Catalogo de generos/categorias del contenido (Accion, Comedia, Drama, etc.).
--------------------------------------------------------------------------------
CREATE TABLE CATEGORIA (
    id_categoria      NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_categoria  VARCHAR2(40)  NOT NULL,
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre_categoria)
);

--------------------------------------------------------------------------------
-- 5. CONTENIDO
-- Peliculas, series o documentales disponibles en el catalogo.
-- Depende de ADMINISTRADOR (quien lo registro/gestiona).
--------------------------------------------------------------------------------
CREATE TABLE CONTENIDO (
    id_contenido       NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo             VARCHAR2(150) NOT NULL,
    descripcion        VARCHAR2(1000),
    anio_lanzamiento   NUMBER(4)     NOT NULL,
    duracion           NUMBER(4)     NOT NULL,  -- minutos
    clasificacion      VARCHAR2(10)  NOT NULL,  -- TODOS, +12, +16, +18
    id_administrador   NUMBER        NOT NULL,
    CONSTRAINT fk_contenido_admin FOREIGN KEY (id_administrador)
        REFERENCES ADMINISTRADOR (id_administrador),
    CONSTRAINT ck_contenido_anio CHECK (anio_lanzamiento BETWEEN 1900 AND 2100),
    CONSTRAINT ck_contenido_duracion CHECK (duracion > 0),
    CONSTRAINT ck_contenido_clasif CHECK (clasificacion IN ('TODOS','+12','+14','+16','+18'))
);

--------------------------------------------------------------------------------
-- 6. SUSCRIPCION
-- Relacion 1:N entre CLIENTE y PLAN: registra el plan activo/historico de cada cliente.
--------------------------------------------------------------------------------
CREATE TABLE SUSCRIPCION (
    id_suscripcion  NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente      NUMBER        NOT NULL,
    id_plan         NUMBER        NOT NULL,
    fecha_inicio    DATE          DEFAULT SYSDATE NOT NULL,
    fecha_fin       DATE,
    estado          VARCHAR2(15)  DEFAULT 'ACTIVA' NOT NULL,
    CONSTRAINT fk_suscripcion_cliente FOREIGN KEY (id_cliente)
        REFERENCES CLIENTE (id_cliente),
    CONSTRAINT fk_suscripcion_plan FOREIGN KEY (id_plan)
        REFERENCES PLAN (id_plan),
    CONSTRAINT ck_suscripcion_estado CHECK (estado IN ('ACTIVA','VENCIDA','CANCELADA')),
    CONSTRAINT ck_suscripcion_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

--------------------------------------------------------------------------------
-- 7. HISTORIAL
-- Relacion N:M entre CLIENTE y CONTENIDO: que vio cada cliente y cuanto avanzo.
--------------------------------------------------------------------------------
CREATE TABLE HISTORIAL (
    id_historial         NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente           NUMBER        NOT NULL,
    id_contenido         NUMBER        NOT NULL,
    fecha_visualizacion  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    progreso             NUMBER(5)     DEFAULT 0 NOT NULL,  -- minutos vistos
    CONSTRAINT fk_historial_cliente FOREIGN KEY (id_cliente)
        REFERENCES CLIENTE (id_cliente),
    CONSTRAINT fk_historial_contenido FOREIGN KEY (id_contenido)
        REFERENCES CONTENIDO (id_contenido),
    CONSTRAINT ck_historial_progreso CHECK (progreso >= 0)
);

--------------------------------------------------------------------------------
-- 8. CONTENIDO_CATEGORIA
-- Tabla puente N:M entre CONTENIDO y CATEGORIA (un contenido puede tener
-- varias categorias, y una categoria agrupa muchos contenidos).
--------------------------------------------------------------------------------
CREATE TABLE CONTENIDO_CATEGORIA (
    id_contenido  NUMBER  NOT NULL,
    id_categoria  NUMBER  NOT NULL,
    CONSTRAINT pk_contenido_categoria PRIMARY KEY (id_contenido, id_categoria),
    CONSTRAINT fk_cc_contenido FOREIGN KEY (id_contenido)
        REFERENCES CONTENIDO (id_contenido),
    CONSTRAINT fk_cc_categoria FOREIGN KEY (id_categoria)
        REFERENCES CATEGORIA (id_categoria)
);

--------------------------------------------------------------------------------
-- 9. DISPOSITIVO
-- Dispositivos (TV, movil, laptop, tablet) vinculados a la cuenta de un cliente.
-- Permite controlar cuantas pantallas usa segun su PLAN.
--------------------------------------------------------------------------------
CREATE TABLE DISPOSITIVO (
    id_dispositivo   NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente       NUMBER        NOT NULL,
    tipo_dispositivo VARCHAR2(30)  NOT NULL,  -- TV, MOVIL, LAPTOP, TABLET, CONSOLA
    nombre_dispositivo VARCHAR2(60),
    fecha_vinculacion DATE         DEFAULT SYSDATE NOT NULL,
    ultima_conexion   TIMESTAMP,
    CONSTRAINT fk_dispositivo_cliente FOREIGN KEY (id_cliente)
        REFERENCES CLIENTE (id_cliente),
    CONSTRAINT ck_dispositivo_tipo CHECK (
        tipo_dispositivo IN ('TV','MOVIL','LAPTOP','TABLET','CONSOLA')
    )
);

--------------------------------------------------------------------------------
-- 10. PAGO
-- Registra cada cobro asociado a una suscripcion (pago mensual del plan).
--------------------------------------------------------------------------------
CREATE TABLE PAGO (
    id_pago         NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_suscripcion  NUMBER        NOT NULL,
    monto           NUMBER(6,2)   NOT NULL,
    fecha_pago      DATE          DEFAULT SYSDATE NOT NULL,
    metodo_pago     VARCHAR2(20)  NOT NULL,  -- TARJETA, PAYPAL, TRANSFERENCIA
    estado_pago     VARCHAR2(15)  DEFAULT 'PAGADO' NOT NULL,
    CONSTRAINT fk_pago_suscripcion FOREIGN KEY (id_suscripcion)
        REFERENCES SUSCRIPCION (id_suscripcion),
    CONSTRAINT ck_pago_monto CHECK (monto >= 0),
    CONSTRAINT ck_pago_metodo CHECK (metodo_pago IN ('TARJETA','PAYPAL','TRANSFERENCIA')),
    CONSTRAINT ck_pago_estado CHECK (estado_pago IN ('PAGADO','PENDIENTE','RECHAZADO'))
);

--------------------------------------------------------------------------------
-- FIN DE LA CREACION DE TABLAS
--------------------------------------------------------------------------------
COMMIT;
