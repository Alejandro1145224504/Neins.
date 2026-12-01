-- ============================================================
--  NEINS - Base de datos completa v3.2
--  Una Pa' La Sed - Licoreria Premium
--
--  Version limpia para MariaDB/MySQL:
--   - Archivo UTF-8 sin BOM.
--   - Solo trae el usuario administrador inicial.
--   - No trae clientes, fiados ni pagos de ejemplo.
--   - Incluye productos, proveedores, inventario, triggers y vistas.
-- ============================================================

-- Selecciona la base de datos de Railway antes de importar este archivo.
-- Esta version no borra ni crea bases de datos.

-- ---------------------------------------------------------------
-- Tabla: Tipo_documento
-- ---------------------------------------------------------------
CREATE TABLE Tipo_documento (
    id_tipo_documento INT PRIMARY KEY AUTO_INCREMENT,
    tipo_documento    VARCHAR(45) NOT NULL
);

-- ---------------------------------------------------------------
-- Tabla: roles
-- [F5] Esta tabla ahora SÃ se usa como FK en Usuarios
-- ---------------------------------------------------------------
CREATE TABLE roles (
    id_roles          INT PRIMARY KEY AUTO_INCREMENT,
    descripcion_roles VARCHAR(45) NOT NULL UNIQUE
);

-- ---------------------------------------------------------------
-- Tabla: medio_pago
-- ---------------------------------------------------------------
CREATE TABLE medio_pago (
    id_medio_pago          INT AUTO_INCREMENT PRIMARY KEY,
    descripcion_medio_pago VARCHAR(45) NOT NULL
);

-- ---------------------------------------------------------------
-- Tabla: Categorias
-- ---------------------------------------------------------------
CREATE TABLE Categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(60) NOT NULL
);

-- ---------------------------------------------------------------
-- Tabla: Usuarios
-- [F1]  Columna foto_perfil agregada para los avatares de la UI
-- [F5]  rol VARCHAR eliminado; ahora usa id_roles FK â†’ roles
-- ---------------------------------------------------------------
CREATE TABLE Usuarios (
    id_usuarios       INT AUTO_INCREMENT PRIMARY KEY,
    nombre            VARCHAR(100) NOT NULL,
    apellidos         VARCHAR(45)  NOT NULL,
    identificacion    VARCHAR(45)  NOT NULL UNIQUE,
    id_tipo_documento INT          NOT NULL,
    correo            VARCHAR(100) NOT NULL UNIQUE,
    telefono          VARCHAR(45)  NOT NULL UNIQUE,
    clave             VARCHAR(255) NOT NULL,
    -- [F10] VARCHAR(255) para BCrypt (60 chars) o SHA2 (64 chars)
    id_roles          INT          NOT NULL DEFAULT 2,
    -- DEFAULT 2 = 'cliente' segÃºn datos iniciales
    foto_perfil       VARCHAR(255) NULL DEFAULT NULL,
    -- [F1]  Ruta o URL de la imagen de perfil (nullable)
    fecha_nacimiento  DATE NULL,
    clave_expira      DATE NULL,
    acepto_terminos   TINYINT(1) NOT NULL DEFAULT 0,
    fecha_acepto_terminos DATETIME NULL,
    ip_acepto_terminos VARCHAR(45) NULL,
    version_terminos  VARCHAR(10) NOT NULL DEFAULT '1.0',
    telefono_verificado TINYINT(1) NOT NULL DEFAULT 0,
    otp_codigo        VARCHAR(6) NULL,
    otp_expira        DATETIME NULL,
    CONSTRAINT fk_usuario_tipodoc FOREIGN KEY (id_tipo_documento)
        REFERENCES Tipo_documento(id_tipo_documento),
    CONSTRAINT fk_usuario_rol FOREIGN KEY (id_roles)
        REFERENCES roles(id_roles)
);

-- ---------------------------------------------------------------
-- Tabla: clientes
-- [F2]  Eliminada la duplicidad de datos personales.
--       Ahora clientes apunta a Usuarios (id_usuario FK).
--       Solo guarda datos exclusivos del crÃ©dito:
--         - cupo_credito        â†’ lÃ­mite mÃ¡ximo de fiado
--         - saldo_pendiente_total â†’ crÃ©dito utilizado actual [F7]
-- ---------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente              INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario              INT           NOT NULL UNIQUE,
    -- [F2] Un usuario â†’ un cliente (relaciÃ³n 1:1)
    cupo_credito            DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    saldo_pendiente_total   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    -- [F7] Se actualiza automÃ¡ticamente con trigger al registrar
    --      fiados y pagos. Permite pintar "CrÃ©dito Utilizado"
    --      sin hacer SUM() en cada peticiÃ³n desde Java.
    CONSTRAINT fk_cliente_usuario FOREIGN KEY (id_usuario)
        REFERENCES Usuarios(id_usuarios)
);

-- ---------------------------------------------------------------
-- Tabla: Productos
-- ---------------------------------------------------------------
CREATE TABLE Productos (
    id_productos  INT AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(100)  NOT NULL,
    precio        DECIMAL(10,2) NOT NULL,
    stock         INT           NOT NULL DEFAULT 0,
    stock_minimo  INT           NOT NULL DEFAULT 5,
    id_categoria  INT,
    estado        TINYINT(1)    NOT NULL DEFAULT 1,
    CONSTRAINT fk_producto_cat FOREIGN KEY (id_categoria)
        REFERENCES Categorias(id_categoria)
);

-- ---------------------------------------------------------------
-- Tabla: proveedores
-- ---------------------------------------------------------------
CREATE TABLE proveedores (
    id_proveedores INT AUTO_INCREMENT PRIMARY KEY,
    razon_social   VARCHAR(100)  NOT NULL,
    nit            VARCHAR(20)   NOT NULL UNIQUE,
    telefono       VARCHAR(45),
    correo         VARCHAR(100),
    saldo_deuda    DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    activo         TINYINT(1)    NOT NULL DEFAULT 1
    -- [F8] Este campo se actualiza automÃ¡ticamente por triggers
);

-- ---------------------------------------------------------------
-- Tabla: Fiado
-- ---------------------------------------------------------------
CREATE TABLE Fiado (
    id_fiado          INT AUTO_INCREMENT PRIMARY KEY,
    fecha_fiado       DATE          NOT NULL,
    fecha_limite_pago DATE          NOT NULL,
    fecha_pago        DATE,
    valor             DECIMAL(10,2) NOT NULL,
    saldo_pendiente   DECIMAL(10,2) NOT NULL,
    estado            VARCHAR(20)   NOT NULL DEFAULT 'Pendiente',
    -- 'Pendiente' | 'Pagado' | 'Vencido'
    id_cliente        INT           NOT NULL,
    id_medio_pago     INT,
    CONSTRAINT fk_fiado_cliente   FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT fk_fiado_mediopago FOREIGN KEY (id_medio_pago)
        REFERENCES medio_pago(id_medio_pago)
);

-- ---------------------------------------------------------------
-- Tabla: Detalle_Fiado
-- ---------------------------------------------------------------
CREATE TABLE Detalle_Fiado (
    id_detalle    INT AUTO_INCREMENT PRIMARY KEY,
    id_fiado      INT           NOT NULL,
    id_productos  INT           NOT NULL,
    cantidad      INT           NOT NULL DEFAULT 1,
    precio_venta  DECIMAL(10,2) NOT NULL,
    subtotal      DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_venta) STORED,
    observacion   VARCHAR(255),
    CONSTRAINT fk_detalle_fiado    FOREIGN KEY (id_fiado)
        REFERENCES Fiado(id_fiado),
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_productos)
        REFERENCES Productos(id_productos)
);

-- ---------------------------------------------------------------
-- Tabla: Pagos
--   Cada abono que hace un cliente. Un fiado puede tener
--   varios pagos parciales hasta quedar en cero.
-- ---------------------------------------------------------------
CREATE TABLE Pagos (
    id_pago       INT AUTO_INCREMENT PRIMARY KEY,
    fecha_pago    DATE          NOT NULL,
    monto         DECIMAL(10,2) NOT NULL,
    id_fiado      INT           NOT NULL,
    id_cliente    INT           NOT NULL,
    id_medio_pago INT           NOT NULL,
    observaciones VARCHAR(255),
    CONSTRAINT fk_pago_fiado   FOREIGN KEY (id_fiado)
        REFERENCES Fiado(id_fiado),
    CONSTRAINT fk_pago_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT fk_pago_medio   FOREIGN KEY (id_medio_pago)
        REFERENCES medio_pago(id_medio_pago)
);

-- ---------------------------------------------------------------
-- Tabla: Solicitudes_Transferencia
-- Registro de comprobantes enviados por Nequi, Daviplata,
-- Bancolombia u otra transferencia. No descuenta la deuda hasta
-- que la licoreria confirme que el dinero fue recibido.
-- ---------------------------------------------------------------
CREATE TABLE Solicitudes_Transferencia (
    id_solicitud     INT AUTO_INCREMENT PRIMARY KEY,
    fecha_solicitud  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto            DECIMAL(10,2) NOT NULL,
    referencia       VARCHAR(80)   NOT NULL,
    estado           VARCHAR(20)   NOT NULL DEFAULT 'Pendiente',
    observaciones    VARCHAR(255),
    id_fiado         INT           NOT NULL,
    id_cliente       INT           NOT NULL,
    id_medio_pago    INT           NOT NULL,
    CONSTRAINT uq_solicitud_referencia UNIQUE (referencia),
    CONSTRAINT fk_soltrans_fiado  FOREIGN KEY (id_fiado) REFERENCES Fiado(id_fiado),
    CONSTRAINT fk_soltrans_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT fk_soltrans_medio  FOREIGN KEY (id_medio_pago) REFERENCES medio_pago(id_medio_pago)
);

-- ---------------------------------------------------------------
-- Tabla: Ventas
--   Ventas de CONTADO (paga en el momento, no fÃ­a).
-- ---------------------------------------------------------------
CREATE TABLE Ventas (
    id_venta      INT AUTO_INCREMENT PRIMARY KEY,
    fecha_venta   DATE          NOT NULL,
    total         DECIMAL(10,2) NOT NULL,
    id_cliente    INT,
    -- puede ser NULL si es venta a desconocido
    id_medio_pago INT           NOT NULL,
    id_usuarios   INT,
    -- quiÃ©n registrÃ³ la venta
    CONSTRAINT fk_venta_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT fk_venta_medio   FOREIGN KEY (id_medio_pago)
        REFERENCES medio_pago(id_medio_pago),
    CONSTRAINT fk_venta_usuario FOREIGN KEY (id_usuarios)
        REFERENCES Usuarios(id_usuarios)
);

-- ---------------------------------------------------------------
-- Tabla: Detalle_Venta
-- ---------------------------------------------------------------
CREATE TABLE Detalle_Venta (
    id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_venta         INT           NOT NULL,
    id_productos     INT           NOT NULL,
    cantidad         INT           NOT NULL DEFAULT 1,
    precio_venta     DECIMAL(10,2) NOT NULL,
    subtotal         DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_venta) STORED,
    CONSTRAINT fk_detventa_venta    FOREIGN KEY (id_venta)
        REFERENCES Ventas(id_venta),
    CONSTRAINT fk_detventa_producto FOREIGN KEY (id_productos)
        REFERENCES Productos(id_productos)
);

-- ---------------------------------------------------------------
-- Tabla: Compras_Proveedor
-- ---------------------------------------------------------------
CREATE TABLE Compras_Proveedor (
    id_compra       INT AUTO_INCREMENT PRIMARY KEY,
    fecha_compra    DATE          NOT NULL,
    fecha_vence     DATE,
    total           DECIMAL(10,2) NOT NULL,
    saldo_pendiente DECIMAL(10,2) NOT NULL,
    estado          VARCHAR(20)   NOT NULL DEFAULT 'Al dia',
    -- 'Al dia' | 'Proximo a vencer' | 'Vencido'
    id_proveedores  INT           NOT NULL,
    id_medio_pago   INT,
    CONSTRAINT fk_compra_proveedor FOREIGN KEY (id_proveedores)
        REFERENCES proveedores(id_proveedores),
    CONSTRAINT fk_compra_medio     FOREIGN KEY (id_medio_pago)
        REFERENCES medio_pago(id_medio_pago)
);

-- ---------------------------------------------------------------
-- Tabla: Detalle_Compra
-- ---------------------------------------------------------------
CREATE TABLE Detalle_Compra (
    id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
    id_compra         INT           NOT NULL,
    id_productos      INT           NOT NULL,
    cantidad          INT           NOT NULL DEFAULT 1,
    precio_costo      DECIMAL(10,2) NOT NULL,
    subtotal          DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_costo) STORED,
    CONSTRAINT fk_detcompra_compra   FOREIGN KEY (id_compra)
        REFERENCES Compras_Proveedor(id_compra),
    CONSTRAINT fk_detcompra_producto FOREIGN KEY (id_productos)
        REFERENCES Productos(id_productos)
);

-- ---------------------------------------------------------------
-- Tabla: Pagos_A_Proveedores   â† NUEVA [F3]
--   Registra cada abono que la licorerÃ­a hace a una factura
--   de proveedor. Permite saber la fecha, el monto y el medio
--   de cada pago parcial, y el indicador "Deuda a Proveedores"
--   baja automÃ¡ticamente vÃ­a trigger.
-- ---------------------------------------------------------------
CREATE TABLE Pagos_A_Proveedores (
    id_pago_prov  INT AUTO_INCREMENT PRIMARY KEY,
    fecha_pago    DATE          NOT NULL,
    monto         DECIMAL(10,2) NOT NULL,
    id_compra     INT           NOT NULL,
    -- a quÃ© factura de compra se le abona
    id_proveedores INT          NOT NULL,
    id_medio_pago INT           NOT NULL,
    observaciones VARCHAR(255),
    CONSTRAINT fk_pagprov_compra     FOREIGN KEY (id_compra)
        REFERENCES Compras_Proveedor(id_compra),
    CONSTRAINT fk_pagprov_proveedor  FOREIGN KEY (id_proveedores)
        REFERENCES proveedores(id_proveedores),
    CONSTRAINT fk_pagprov_medio      FOREIGN KEY (id_medio_pago)
        REFERENCES medio_pago(id_medio_pago)
);

-- ---------------------------------------------------------------
-- Tabla: Movimientos_Inventario
-- ---------------------------------------------------------------
CREATE TABLE Movimientos_Inventario (
    id_movimiento    INT AUTO_INCREMENT PRIMARY KEY,
    fecha_movimiento DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_movimiento  VARCHAR(20)  NOT NULL,
    -- 'entrada' | 'salida' | 'ajuste'
    id_productos     INT          NOT NULL,
    cantidad         INT          NOT NULL,
    stock_anterior   INT          NOT NULL,
    stock_nuevo      INT          NOT NULL,
    id_referencia    INT,
    tabla_referencia VARCHAR(40),
    id_usuarios      INT,
    observacion      VARCHAR(255),
    CONSTRAINT fk_mov_producto FOREIGN KEY (id_productos)
        REFERENCES Productos(id_productos),
    CONSTRAINT fk_mov_usuario  FOREIGN KEY (id_usuarios)
        REFERENCES Usuarios(id_usuarios)
);

-- ---------------------------------------------------------------
-- Tabla: Alertas
-- [F9] Columna id_usuarios_destino agregada para filtrar
--      alertas por destinatario. NULL = alerta global (todos).
-- ---------------------------------------------------------------
CREATE TABLE Alertas (
    id_alerta            INT AUTO_INCREMENT PRIMARY KEY,
    tipo                 VARCHAR(30)  NOT NULL,
    -- 'stock_bajo' | 'fiado_vencido' | 'deuda_vencida' | 'manual'
    descripcion          VARCHAR(255) NOT NULL,
    fecha_alerta         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    leida                TINYINT(1)   NOT NULL DEFAULT 0,
    id_referencia        INT,
    tabla_referencia     VARCHAR(40),
    id_usuarios_destino  INT          NULL DEFAULT NULL,
    -- [F9] NULL = visible para todos los admins
    --      INT  = solo para ese usuario especÃ­fico
    CONSTRAINT fk_alerta_usuario FOREIGN KEY (id_usuarios_destino)
        REFERENCES Usuarios(id_usuarios)
);

-- ================================================================
--  TRIGGERS
-- ================================================================

DELIMITER $$

-- ---------------------------------------------------------------
-- TRIGGER 1: Fiado â†’ descontar stock + bitÃ¡cora + alerta
-- [F6] ValidaciÃ³n de stock negativo con SIGNAL
-- [F7] Actualiza saldo_pendiente_total del cliente
-- ---------------------------------------------------------------
CREATE TRIGGER trg_detfiado_after_insert
AFTER INSERT ON Detalle_Fiado
FOR EACH ROW
BEGIN
    DECLARE stock_antes   INT;
    DECLARE stock_despues INT;
    DECLARE min_stock     INT;
    DECLARE cliente_id    INT;

    SELECT stock, stock_minimo INTO stock_antes, min_stock
    FROM Productos WHERE id_productos = NEW.id_productos;

    -- [F6] Bloquear si no hay stock suficiente
    IF stock_antes < NEW.cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock insuficiente: no se puede registrar el fiado';
    END IF;

    SET stock_despues = stock_antes - NEW.cantidad;

    UPDATE Productos
    SET stock = stock_despues
    WHERE id_productos = NEW.id_productos;

    -- BitÃ¡cora
    INSERT INTO Movimientos_Inventario
        (tipo_movimiento, id_productos, cantidad, stock_anterior, stock_nuevo,
         id_referencia, tabla_referencia, observacion)
    VALUES
        ('salida', NEW.id_productos, -NEW.cantidad, stock_antes, stock_despues,
         NEW.id_fiado, 'Fiado', CONCAT('Fiado #', NEW.id_fiado));

    -- [F7] Sumar el subtotal al saldo_pendiente_total del cliente
    SELECT id_cliente INTO cliente_id
    FROM Fiado WHERE id_fiado = NEW.id_fiado;

    UPDATE clientes
    SET saldo_pendiente_total = saldo_pendiente_total + (NEW.cantidad * NEW.precio_venta)
    WHERE id_cliente = cliente_id;

    -- [F9] Alerta de stock bajo con destinatario = NULL (alerta global para admins)
    IF stock_despues <= min_stock THEN
        INSERT INTO Alertas (tipo, descripcion, id_referencia, tabla_referencia, id_usuarios_destino)
        VALUES ('stock_bajo',
                CONCAT('Stock bajo: producto id=', NEW.id_productos,
                       ' â€” quedan ', stock_despues, ' unidades'),
                NEW.id_productos, 'Productos', NULL);
    END IF;
END$$

-- ---------------------------------------------------------------
-- TRIGGER 2: Venta de contado â†’ descontar stock + bitÃ¡cora
-- [F6] ValidaciÃ³n de stock negativo
-- ---------------------------------------------------------------
CREATE TRIGGER trg_detventa_after_insert
AFTER INSERT ON Detalle_Venta
FOR EACH ROW
BEGIN
    DECLARE stock_antes   INT;
    DECLARE stock_despues INT;
    DECLARE min_stock     INT;

    SELECT stock, stock_minimo INTO stock_antes, min_stock
    FROM Productos WHERE id_productos = NEW.id_productos;

    -- [F6] Bloquear si no hay stock suficiente
    IF stock_antes < NEW.cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock insuficiente: no se puede registrar la venta';
    END IF;

    SET stock_despues = stock_antes - NEW.cantidad;

    UPDATE Productos
    SET stock = stock_despues
    WHERE id_productos = NEW.id_productos;

    INSERT INTO Movimientos_Inventario
        (tipo_movimiento, id_productos, cantidad, stock_anterior, stock_nuevo,
         id_referencia, tabla_referencia, observacion)
    VALUES
        ('salida', NEW.id_productos, -NEW.cantidad, stock_antes, stock_despues,
         NEW.id_venta, 'Ventas', CONCAT('Venta #', NEW.id_venta));

    IF stock_despues <= min_stock THEN
        INSERT INTO Alertas (tipo, descripcion, id_referencia, tabla_referencia, id_usuarios_destino)
        VALUES ('stock_bajo',
                CONCAT('Stock bajo: producto id=', NEW.id_productos,
                       ' â€” quedan ', stock_despues, ' unidades'),
                NEW.id_productos, 'Productos', NULL);
    END IF;
END$$

-- ---------------------------------------------------------------
-- TRIGGER 3: Compra a proveedor â†’ aumentar stock + bitÃ¡cora
-- [F8] Ahora tambiÃ©n actualiza saldo_deuda del proveedor
-- ---------------------------------------------------------------
CREATE TRIGGER trg_detcompra_after_insert
AFTER INSERT ON Detalle_Compra
FOR EACH ROW
BEGIN
    DECLARE stock_antes    INT;
    DECLARE stock_despues  INT;
    DECLARE prov_id        INT;

    SELECT stock INTO stock_antes
    FROM Productos WHERE id_productos = NEW.id_productos;

    SET stock_despues = stock_antes + NEW.cantidad;

    UPDATE Productos
    SET stock = stock_despues
    WHERE id_productos = NEW.id_productos;

    INSERT INTO Movimientos_Inventario
        (tipo_movimiento, id_productos, cantidad, stock_anterior, stock_nuevo,
         id_referencia, tabla_referencia, observacion)
    VALUES
        ('entrada', NEW.id_productos, NEW.cantidad, stock_antes, stock_despues,
         NEW.id_compra, 'Compras_Proveedor', CONCAT('Compra #', NEW.id_compra));

    -- [F8] Sumar el subtotal de esta lÃ­nea al saldo_deuda del proveedor
    SELECT id_proveedores INTO prov_id
    FROM Compras_Proveedor WHERE id_compra = NEW.id_compra;

    UPDATE proveedores
    SET saldo_deuda = saldo_deuda + (NEW.cantidad * NEW.precio_costo)
    WHERE id_proveedores = prov_id;
END$$

-- ---------------------------------------------------------------
-- TRIGGER 4: Pago a cliente â†’ actualizar saldo del fiado
-- [F4] Reescrito como BEFORE INSERT para evitar Error 1442
-- [F7] TambiÃ©n reduce saldo_pendiente_total del cliente
-- ---------------------------------------------------------------
CREATE TRIGGER trg_pago_before_insert
BEFORE INSERT ON Pagos
FOR EACH ROW
BEGIN
    DECLARE saldo_actual  DECIMAL(10,2);
    DECLARE nuevo_saldo   DECIMAL(10,2);
    DECLARE cliente_fiado INT;

    SELECT saldo_pendiente, id_cliente INTO saldo_actual, cliente_fiado
    FROM Fiado WHERE id_fiado = NEW.id_fiado;

    IF cliente_fiado IS NULL OR NEW.id_cliente <> cliente_fiado
            OR NEW.monto <= 0 OR NEW.monto > saldo_actual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pago invalido: verifica fiado, cliente y monto';
    END IF;

    SET nuevo_saldo = GREATEST(0, saldo_actual - NEW.monto);

    -- Actualizar el fiado directamente dentro del BEFORE INSERT
    -- (modifica otra tabla, no la misma que dispara â†’ sin Error 1442)
    UPDATE Fiado
    SET saldo_pendiente = nuevo_saldo,
        estado     = IF(nuevo_saldo <= 0, 'Pagado', estado),
        fecha_pago = IF(nuevo_saldo <= 0, NEW.fecha_pago, fecha_pago)
    WHERE id_fiado = NEW.id_fiado;

    -- [F7] Reducir saldo_pendiente_total del cliente
    UPDATE clientes
    SET saldo_pendiente_total = GREATEST(0, saldo_pendiente_total - NEW.monto)
    -- GREATEST(0,...) evita que baje de 0 por pagos en exceso
    WHERE id_cliente = NEW.id_cliente;
END$$

-- ---------------------------------------------------------------
-- TRIGGER 5: Pago a proveedor â†’ reduce saldo en Compras y en
--            proveedores.saldo_deuda   [F3]
-- ---------------------------------------------------------------
CREATE TRIGGER trg_pagprov_before_insert
BEFORE INSERT ON Pagos_A_Proveedores
FOR EACH ROW
BEGIN
    DECLARE nuevo_saldo_compra DECIMAL(10,2);
    DECLARE proveedor_compra INT;

    -- Reducir saldo_pendiente de la factura de compra
    SELECT saldo_pendiente - NEW.monto, id_proveedores
    INTO nuevo_saldo_compra, proveedor_compra
    FROM Compras_Proveedor WHERE id_compra = NEW.id_compra;

    IF proveedor_compra IS NULL OR NEW.id_proveedores <> proveedor_compra
            OR NEW.monto <= 0 OR nuevo_saldo_compra < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pago a proveedor invalido: verifica factura, proveedor y monto';
    END IF;

    UPDATE Compras_Proveedor
    SET saldo_pendiente = nuevo_saldo_compra,
        estado = IF(nuevo_saldo_compra <= 0, 'Al dia', estado)
    WHERE id_compra = NEW.id_compra;

    -- Reducir saldo_deuda del proveedor
    UPDATE proveedores
    SET saldo_deuda = GREATEST(0, saldo_deuda - NEW.monto)
    WHERE id_proveedores = NEW.id_proveedores;
END$$

DELIMITER ;

-- ================================================================
--  VISTA: v_clientes_completo
--  Une Usuarios + clientes para que Java haga un solo SELECT
--  y obtenga nombre, correo, cupo, saldo, foto, etc.
--  Especialmente util para la tabla "Clientes con mayor deuda"
--  y la vista del cliente.
-- ================================================================
CREATE VIEW v_clientes_completo AS
SELECT
    c.id_cliente,
    u.id_usuarios,
    u.nombre,
    u.apellidos,
    CONCAT(u.nombre, ' ', u.apellidos) AS nombre_completo,
    u.identificacion,
    td.tipo_documento,
    u.correo,
    u.telefono,
    u.foto_perfil,
    u.fecha_nacimiento,
    u.acepto_terminos,
    u.fecha_acepto_terminos,
    u.telefono_verificado,
    c.cupo_credito,
    c.saldo_pendiente_total,
    (c.cupo_credito - c.saldo_pendiente_total) AS disponible_para_fiar,
    ROUND((c.saldo_pendiente_total / NULLIF(c.cupo_credito, 0)) * 100, 1) AS porcentaje_utilizado
FROM clientes c
INNER JOIN Usuarios u ON c.id_usuario = u.id_usuarios
INNER JOIN Tipo_documento td ON td.id_tipo_documento = u.id_tipo_documento;

-- ================================================================
--  VISTA: v_deuda_proveedores
--  Suma total de deuda activa a proveedores para el KPI
--  "Deuda a Proveedores $1.800.000" del panel administrativo.
-- ================================================================
CREATE VIEW v_deuda_proveedores AS
SELECT
    p.id_proveedores,
    p.razon_social,
    p.nit,
    p.saldo_deuda,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM Compras_Proveedor cp
            WHERE cp.id_proveedores = p.id_proveedores
              AND cp.fecha_vence < CURDATE()
              AND cp.saldo_pendiente > 0
        ) THEN 'Vencido'
        WHEN EXISTS (
            SELECT 1 FROM Compras_Proveedor cp
            WHERE cp.id_proveedores = p.id_proveedores
              AND cp.fecha_vence BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
              AND cp.saldo_pendiente > 0
        ) THEN 'Proximo a vencer'
        ELSE 'Al dia'
    END AS estado_calculado
FROM proveedores p;

-- ================================================================
--  DATOS INICIALES
-- ================================================================

INSERT INTO Tipo_documento (tipo_documento)
VALUES ('Cedula de ciudadania'), ('Cedula de extranjeria'), ('Pasaporte'), ('Tarjeta de identidad');

-- [F5] roles se inserta primero para que Usuarios lo referencie
INSERT INTO roles (descripcion_roles)
VALUES ('administrador'), ('cliente');

INSERT INTO medio_pago (descripcion_medio_pago)
VALUES ('Efectivo'), ('Transferencia'), ('Nequi'), ('Daviplata'), ('Bancolombia');

INSERT INTO Categorias (nombre)
VALUES ('Licores'), ('Cervezas'), ('Vinos'), ('Aguardientes'), ('Rones'), ('Otros');

-- [F5]  id_roles=1 â†’ administrador
-- [F10] ContraseÃ±a hasheada con SHA2-256 como mÃ­nimo de seguridad.
--       IMPORTANTE: en Java (NetBeans) reemplazar SHA2 por BCrypt
--       antes de salir a producciÃ³n. La clave real es 'admin123'.
INSERT INTO Usuarios
    (nombre, apellidos, identificacion, id_tipo_documento, correo, telefono, clave, id_roles, foto_perfil,
     clave_expira, acepto_terminos, fecha_acepto_terminos, version_terminos)
VALUES
    ('Administrador', 'Sistema', '1234567890', 1, 'admin@neins.com', '3000000000',
     SHA2('admin123', 256), 1, NULL, DATE_ADD(CURDATE(), INTERVAL 30 DAY), TRUE, NOW(), '1.0');

INSERT INTO proveedores (razon_social, nit, telefono, correo, saldo_deuda)
VALUES
    ('Bavaria S.A.',           '860034313-7', '6012345678', 'ventas@bavaria.com',  0.00),
    ('Postobon S.A.',          '860002479-3', '6019876543', 'ventas@postobon.com', 0.00),
    ('Licores Antioquia',      '800197268-4', '6044321098', 'ventas@licant.com',   0.00),
    ('Distribuidora Nacional', '900123456-1', '6015551234', 'dist@nacional.com',   0.00);
INSERT INTO Productos (nombre, precio, stock, stock_minimo, id_categoria)
VALUES
    ('Cerveza Poker x24',   45000.00, 0,  5, 2),
    ('Aguardiente 750ml',   28000.00, 0,  5, 4),
    ('Whisky Black Label', 210000.00, 0,  3, 1),
    ('Ron Medellin 750ml',  38000.00, 0,  5, 5),
    ('Vino Tinto 750ml',    55000.00, 0,  4, 3);

-- ================================================================
--  Datos iniciales de inventario/proveedores.
--  No se insertan usuarios cliente, fiados ni pagos precargados.
-- ================================================================

INSERT INTO Compras_Proveedor (fecha_compra, fecha_vence, total, saldo_pendiente, estado, id_proveedores, id_medio_pago)
VALUES
    ('2026-05-01', '2026-05-20', 800000.00, 800000.00, 'Vencido', 1, 2),
    ('2026-05-04', '2026-06-05', 300000.00, 300000.00, 'Proximo a vencer', 2, 2),
    ('2026-05-08', '2026-05-25', 700000.00, 700000.00, 'Vencido', 3, 2);

INSERT INTO Detalle_Compra (id_compra, id_productos, cantidad, precio_costo)
VALUES
    (1, 1, 20, 40000.00),
    (2, 5,  6, 50000.00),
    (3, 3,  4, 100000.00),
    (3, 4,  5, 40000.00),
    (3, 2,  5, 20000.00);

-- Neins: procedimientos almacenados para las operaciones CRUD de los DAO.
-- Compatible con MySQL 8 / Railway MySQL. Ejecutar después del esquema base.
DELIMITER $$

-- Neins: procedimientos almacenados para las operaciones CRUD de los DAO.
-- Compatible con MySQL 8 / Railway MySQL. Ejecutar después del esquema base.
DELIMITER $$

-- Neins: procedimientos almacenados para las operaciones CRUD de los DAO.
-- Compatible con MySQL 8 / Railway MySQL. Ejecutar después del esquema base.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_tipo_documento_create$$
CREATE PROCEDURE sp_tipo_documento_create(IN p_tipo VARCHAR(45)) BEGIN INSERT INTO Tipo_documento(tipo_documento) VALUES(p_tipo); END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_read$$
CREATE PROCEDURE sp_tipo_documento_read() BEGIN SELECT id_tipo_documento,tipo_documento FROM Tipo_documento ORDER BY tipo_documento; END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_update$$
CREATE PROCEDURE sp_tipo_documento_update(IN p_id INT,IN p_tipo VARCHAR(45)) BEGIN UPDATE Tipo_documento SET tipo_documento=p_tipo WHERE id_tipo_documento=p_id; END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_delete$$
CREATE PROCEDURE sp_tipo_documento_delete(IN p_id INT) BEGIN DELETE FROM Tipo_documento WHERE id_tipo_documento=p_id; END$$

DROP PROCEDURE IF EXISTS sp_rol_create$$
CREATE PROCEDURE sp_rol_create(IN p_descripcion VARCHAR(45)) BEGIN INSERT INTO roles(descripcion_roles) VALUES(p_descripcion); END$$
DROP PROCEDURE IF EXISTS sp_rol_read$$
CREATE PROCEDURE sp_rol_read() BEGIN SELECT id_roles,descripcion_roles FROM roles ORDER BY descripcion_roles; END$$
DROP PROCEDURE IF EXISTS sp_rol_update$$
CREATE PROCEDURE sp_rol_update(IN p_id INT,IN p_descripcion VARCHAR(45)) BEGIN UPDATE roles SET descripcion_roles=p_descripcion WHERE id_roles=p_id; END$$
DROP PROCEDURE IF EXISTS sp_rol_delete$$
CREATE PROCEDURE sp_rol_delete(IN p_id INT) BEGIN DELETE FROM roles WHERE id_roles=p_id; END$$

DROP PROCEDURE IF EXISTS sp_medio_pago_create$$
CREATE PROCEDURE sp_medio_pago_create(IN p_descripcion VARCHAR(45)) BEGIN INSERT INTO medio_pago(descripcion_medio_pago) VALUES(p_descripcion); END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_read$$
CREATE PROCEDURE sp_medio_pago_read() BEGIN SELECT id_medio_pago,descripcion_medio_pago FROM medio_pago ORDER BY descripcion_medio_pago; END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_update$$
CREATE PROCEDURE sp_medio_pago_update(IN p_id INT,IN p_descripcion VARCHAR(45)) BEGIN UPDATE medio_pago SET descripcion_medio_pago=p_descripcion WHERE id_medio_pago=p_id; END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_delete$$
CREATE PROCEDURE sp_medio_pago_delete(IN p_id INT) BEGIN DELETE FROM medio_pago WHERE id_medio_pago=p_id; END$$

DROP PROCEDURE IF EXISTS sp_producto_create$$
CREATE PROCEDURE sp_producto_create(IN p_nombre VARCHAR(100),IN p_precio DECIMAL(10,2),IN p_stock INT) BEGIN INSERT INTO Productos(nombre,precio,stock) VALUES(p_nombre,p_precio,p_stock); END$$
DROP PROCEDURE IF EXISTS sp_producto_read$$
CREATE PROCEDURE sp_producto_read() BEGIN SELECT id_productos,nombre,precio,stock FROM Productos WHERE COALESCE(estado,1)=1 ORDER BY nombre; END$$
DROP PROCEDURE IF EXISTS sp_producto_update$$
CREATE PROCEDURE sp_producto_update(IN p_id INT,IN p_nombre VARCHAR(100),IN p_precio DECIMAL(10,2),IN p_stock INT) BEGIN UPDATE Productos SET nombre=p_nombre,precio=p_precio,stock=p_stock WHERE id_productos=p_id; END$$
DROP PROCEDURE IF EXISTS sp_producto_delete$$
CREATE PROCEDURE sp_producto_delete(IN p_id INT) BEGIN UPDATE Productos SET estado=0 WHERE id_productos=p_id; END$$

DROP PROCEDURE IF EXISTS sp_proveedor_create$$
CREATE PROCEDURE sp_proveedor_create(IN p_razon VARCHAR(100),IN p_nit VARCHAR(20)) BEGIN INSERT INTO proveedores(razon_social,nit) VALUES(p_razon,p_nit); END$$
DROP PROCEDURE IF EXISTS sp_proveedor_read$$
CREATE PROCEDURE sp_proveedor_read() BEGIN SELECT id_proveedores,razon_social,nit FROM proveedores WHERE activo=1 ORDER BY razon_social; END$$
DROP PROCEDURE IF EXISTS sp_proveedor_update$$
CREATE PROCEDURE sp_proveedor_update(IN p_id INT,IN p_razon VARCHAR(100),IN p_nit VARCHAR(20)) BEGIN UPDATE proveedores SET razon_social=p_razon,nit=p_nit WHERE id_proveedores=p_id; END$$
DROP PROCEDURE IF EXISTS sp_proveedor_delete$$
CREATE PROCEDURE sp_proveedor_delete(IN p_id INT) BEGIN UPDATE proveedores SET activo=0 WHERE id_proveedores=p_id; END$$

DROP PROCEDURE IF EXISTS sp_cliente_create$$
CREATE PROCEDURE sp_cliente_create(IN p_usuario INT,IN p_cupo DECIMAL(10,2)) BEGIN INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) VALUES(p_usuario,p_cupo,0.00); END$$
DROP PROCEDURE IF EXISTS sp_cliente_read$$
CREATE PROCEDURE sp_cliente_read() BEGIN SELECT id_cliente,id_usuarios,nombre,apellidos,identificacion,tipo_documento,telefono,correo,cupo_credito,saldo_pendiente_total FROM v_clientes_completo ORDER BY nombre,apellidos; END$$
DROP PROCEDURE IF EXISTS sp_cliente_update$$
CREATE PROCEDURE sp_cliente_update(IN p_id INT,IN p_cupo DECIMAL(10,2)) BEGIN IF p_cupo>=0 THEN UPDATE clientes SET cupo_credito=p_cupo WHERE id_cliente=p_id; ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El cupo no puede ser negativo'; END IF; END$$
DROP PROCEDURE IF EXISTS sp_cliente_delete$$
CREATE PROCEDURE sp_cliente_delete(IN p_id INT) BEGIN DELETE FROM clientes WHERE id_cliente=p_id; END$$
DROP PROCEDURE IF EXISTS sp_cliente_candidatos$$
CREATE PROCEDURE sp_cliente_candidatos() BEGIN SELECT u.id_usuarios,u.nombre,u.apellidos,u.identificacion,u.telefono,u.correo FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles LEFT JOIN clientes c ON c.id_usuario=u.id_usuarios WHERE LOWER(r.descripcion_roles)='cliente' AND c.id_cliente IS NULL ORDER BY u.nombre,u.apellidos; END$$
DROP PROCEDURE IF EXISTS sp_cliente_validar_duplicado$$
CREATE PROCEDURE sp_cliente_validar_duplicado(IN p_telefono VARCHAR(45),IN p_identificacion VARCHAR(45)) BEGIN SELECT COUNT(*) AS total FROM Usuarios WHERE telefono=p_telefono OR identificacion=p_identificacion; END$$

DROP PROCEDURE IF EXISTS sp_fiado_create$$
CREATE PROCEDURE sp_fiado_create(IN p_fecha DATE,IN p_limite DATE,IN p_pago DATE,IN p_valor DECIMAL(10,2),IN p_saldo DECIMAL(10,2),IN p_estado VARCHAR(20),IN p_cliente INT,IN p_medio INT)
BEGIN
  INSERT INTO Fiado(fecha_fiado,fecha_limite_pago,fecha_pago,valor,saldo_pendiente,estado,id_cliente,id_medio_pago)
  VALUES(p_fecha,p_limite,p_pago,p_valor,p_saldo,p_estado,p_cliente,NULLIF(p_medio,0));
  UPDATE clientes SET saldo_pendiente_total=saldo_pendiente_total+p_saldo WHERE id_cliente=p_cliente;
END$$
DROP PROCEDURE IF EXISTS sp_fiado_read$$
CREATE PROCEDURE sp_fiado_read() BEGIN SELECT id_fiado,fecha_fiado,fecha_limite_pago,fecha_pago,valor,saldo_pendiente,id_cliente,id_medio_pago FROM Fiado ORDER BY fecha_fiado DESC,id_fiado DESC; END$$
DROP PROCEDURE IF EXISTS sp_fiado_update$$
CREATE PROCEDURE sp_fiado_update(IN p_fecha DATE,IN p_limite DATE,IN p_pago DATE,IN p_valor DECIMAL(10,2),IN p_cliente INT,IN p_medio INT,IN p_id INT)
BEGIN UPDATE Fiado SET fecha_fiado=p_fecha,fecha_limite_pago=p_limite,fecha_pago=p_pago,valor=p_valor,id_cliente=p_cliente,id_medio_pago=NULLIF(p_medio,0) WHERE id_fiado=p_id; END$$
DROP PROCEDURE IF EXISTS sp_fiado_delete$$
CREATE PROCEDURE sp_fiado_delete(IN p_id INT) BEGIN DELETE FROM Fiado WHERE id_fiado=p_id; END$$

DROP PROCEDURE IF EXISTS sp_usuario_create$$
CREATE PROCEDURE sp_usuario_create(
  IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_identificacion VARCHAR(45),
  IN p_tipo_documento INT,IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_clave VARCHAR(255),
  IN p_rol INT,IN p_foto VARCHAR(255),IN p_nacimiento DATE,IN p_clave_expira DATE,
  IN p_terminos TINYINT,IN p_ip VARCHAR(45),IN p_version VARCHAR(10))
BEGIN
  INSERT INTO Usuarios(nombre,apellidos,identificacion,id_tipo_documento,correo,telefono,clave,id_roles,foto_perfil,fecha_nacimiento,clave_expira,acepto_terminos,fecha_acepto_terminos,ip_acepto_terminos,version_terminos)
  VALUES(p_nombre,p_apellidos,p_identificacion,p_tipo_documento,p_correo,p_telefono,SHA2(p_clave,256),p_rol,p_foto,p_nacimiento,p_clave_expira,p_terminos,IF(p_terminos=1,NOW(),NULL),p_ip,p_version);
  IF EXISTS(SELECT 1 FROM roles WHERE id_roles=p_rol AND LOWER(descripcion_roles)='cliente') THEN
    INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) VALUES(LAST_INSERT_ID(),0.00,0.00);
  END IF;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_read$$
CREATE PROCEDURE sp_usuario_read() BEGIN SELECT u.*,r.descripcion_roles FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles ORDER BY u.id_usuarios DESC; END$$
DROP PROCEDURE IF EXISTS sp_usuario_buscar_correo$$
CREATE PROCEDURE sp_usuario_buscar_correo(IN p_correo VARCHAR(100)) BEGIN SELECT u.*,r.descripcion_roles FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles WHERE u.correo=p_correo; END$$
DROP PROCEDURE IF EXISTS sp_usuario_update$$
CREATE PROCEDURE sp_usuario_update(
  IN p_id INT,IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_identificacion VARCHAR(45),
  IN p_tipo_documento INT,IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_clave VARCHAR(255),
  IN p_rol INT,IN p_foto VARCHAR(255),IN p_nacimiento DATE,IN p_clave_expira DATE,
  IN p_terminos TINYINT,IN p_ip VARCHAR(45),IN p_version VARCHAR(10))
BEGIN
  UPDATE Usuarios SET nombre=p_nombre,apellidos=p_apellidos,identificacion=p_identificacion,id_tipo_documento=p_tipo_documento,
    correo=p_correo,telefono=p_telefono,clave=IF(p_clave IS NULL OR p_clave='',clave,SHA2(p_clave,256)),id_roles=p_rol,
    foto_perfil=p_foto,fecha_nacimiento=p_nacimiento,clave_expira=p_clave_expira,acepto_terminos=p_terminos,
    fecha_acepto_terminos=IF(p_terminos=1 AND acepto_terminos=0,NOW(),fecha_acepto_terminos),
    ip_acepto_terminos=IF(p_terminos=1 AND (ip_acepto_terminos IS NULL OR ip_acepto_terminos=''),p_ip,ip_acepto_terminos),
    version_terminos=p_version WHERE id_usuarios=p_id;
  IF EXISTS(SELECT 1 FROM roles WHERE id_roles=p_rol AND LOWER(descripcion_roles)='cliente') THEN
    INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total)
      SELECT p_id,0.00,0.00 WHERE NOT EXISTS(SELECT 1 FROM clientes WHERE id_usuario=p_id);
  END IF;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_delete$$
CREATE PROCEDURE sp_usuario_delete(IN p_id INT)
BEGIN DELETE FROM clientes WHERE id_usuario=p_id; DELETE FROM Usuarios WHERE id_usuarios=p_id; END$$

DROP PROCEDURE IF EXISTS sp_usuario_cambiar_clave$$
CREATE PROCEDURE sp_usuario_cambiar_clave(IN p_id INT,IN p_clave VARCHAR(255))
BEGIN UPDATE Usuarios SET clave=SHA2(p_clave,256),clave_expira=DATE_ADD(CURDATE(),INTERVAL 30 DAY) WHERE id_usuarios=p_id; END$$
DROP PROCEDURE IF EXISTS sp_usuario_actualizar_perfil$$
CREATE PROCEDURE sp_usuario_actualizar_perfil(IN p_id INT,IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_foto VARCHAR(255))
BEGIN UPDATE Usuarios SET nombre=p_nombre,apellidos=p_apellidos,correo=p_correo,telefono=p_telefono,foto_perfil=COALESCE(p_foto,foto_perfil) WHERE id_usuarios=p_id; END$$
DROP PROCEDURE IF EXISTS sp_usuario_resolver_cliente$$
CREATE PROCEDURE sp_usuario_resolver_cliente(IN p_usuario INT,OUT p_cliente INT)
BEGIN
  INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) SELECT p_usuario,0.00,0.00 WHERE NOT EXISTS(SELECT 1 FROM clientes WHERE id_usuario=p_usuario);
  SELECT id_cliente INTO p_cliente FROM clientes WHERE id_usuario=p_usuario LIMIT 1;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_resolver_rol$$
CREATE PROCEDURE sp_usuario_resolver_rol(IN p_nombre VARCHAR(45),OUT p_rol INT)
BEGIN SET p_rol=NULL; SELECT id_roles INTO p_rol FROM roles WHERE LOWER(descripcion_roles)=LOWER(p_nombre) LIMIT 1; END$$
DROP PROCEDURE IF EXISTS sp_usuario_campo_duplicado$$
CREATE PROCEDURE sp_usuario_campo_duplicado(IN p_campo VARCHAR(20),IN p_valor VARCHAR(100),IN p_id_excluir INT,OUT p_total INT)
BEGIN
  IF p_campo='correo' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE correo=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSEIF p_campo='telefono' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE telefono=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSEIF p_campo='identificacion' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE identificacion=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Campo de validación no permitido'; END IF;
END$$

DROP PROCEDURE IF EXISTS sp_proveedor_actualizar_deuda$$
CREATE PROCEDURE sp_proveedor_actualizar_deuda(IN p_id INT,IN p_saldo DECIMAL(10,2))
BEGIN UPDATE proveedores SET saldo_deuda=p_saldo WHERE id_proveedores=p_id AND p_saldo>=0; END$$

DROP PROCEDURE IF EXISTS sp_solicitud_pago_create$$
CREATE PROCEDURE sp_solicitud_pago_create(IN p_monto DECIMAL(10,2),IN p_referencia VARCHAR(80),IN p_observaciones VARCHAR(255),IN p_fiado INT,IN p_cliente INT,IN p_medio INT,OUT p_id INT)
BEGIN
  INSERT INTO Solicitudes_Transferencia(monto,referencia,estado,observaciones,id_fiado,id_cliente,id_medio_pago)
  VALUES(p_monto,p_referencia,'Pendiente',p_observaciones,p_fiado,p_cliente,p_medio);
  SET p_id=LAST_INSERT_ID();
END$$
DROP PROCEDURE IF EXISTS sp_pago_confirmar_solicitud$$
CREATE PROCEDURE sp_pago_confirmar_solicitud(IN p_solicitud INT)
BEGIN
  DECLARE v_monto DECIMAL(10,2); DECLARE v_fiado INT; DECLARE v_cliente INT; DECLARE v_medio INT; DECLARE v_estado VARCHAR(20);
  SELECT monto,id_fiado,id_cliente,id_medio_pago,estado INTO v_monto,v_fiado,v_cliente,v_medio,v_estado FROM Solicitudes_Transferencia WHERE id_solicitud=p_solicitud FOR UPDATE;
  IF v_estado IS NULL OR LOWER(v_estado)<>'pendiente' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La solicitud ya fue procesada o no existe'; END IF;
  INSERT INTO Pagos(fecha_pago,monto,id_fiado,id_cliente,id_medio_pago,observaciones) VALUES(CURDATE(),v_monto,v_fiado,v_cliente,v_medio,CONCAT('Pago confirmado desde solicitud #',p_solicitud));
  UPDATE Solicitudes_Transferencia SET estado='Aprobado',observaciones='Pago confirmado por administración' WHERE id_solicitud=p_solicitud;
END$$

DROP PROCEDURE IF EXISTS sp_cliente_compra_create_fiado$$
CREATE PROCEDURE sp_cliente_compra_create_fiado(IN p_total DECIMAL(10,2),IN p_cliente INT,OUT p_fiado INT)
BEGIN
  INSERT INTO Fiado(fecha_fiado,fecha_limite_pago,valor,saldo_pendiente,estado,id_cliente,id_medio_pago)
  VALUES(CURDATE(),DATE_ADD(CURDATE(),INTERVAL 30 DAY),p_total,p_total,'Pendiente',p_cliente,1);
  SET p_fiado=LAST_INSERT_ID();
END$$
DROP PROCEDURE IF EXISTS sp_fiado_agregar_detalle$$
CREATE PROCEDURE sp_fiado_agregar_detalle(IN p_fiado INT,IN p_producto INT,IN p_cantidad INT,IN p_precio DECIMAL(10,2),IN p_observacion VARCHAR(255))
BEGIN INSERT INTO Detalle_Fiado(id_fiado,id_productos,cantidad,precio_venta,observacion) VALUES(p_fiado,p_producto,p_cantidad,p_precio,p_observacion); END$$
DROP PROCEDURE IF EXISTS sp_fiado_registrar_alertas$$
CREATE PROCEDURE sp_fiado_registrar_alertas(IN p_usuario INT,IN p_fiado INT,IN p_total DECIMAL(10,2),IN p_productos VARCHAR(255))
BEGIN
  DECLARE v_nombre VARCHAR(150); SELECT CONCAT(nombre,' ',apellidos) INTO v_nombre FROM Usuarios WHERE id_usuarios=p_usuario;
  INSERT INTO Alertas(tipo,descripcion,id_referencia,tabla_referencia,id_usuarios_destino)
  VALUES('nuevo_fiado',CONCAT('Registraste un fiado por $',p_total,': ',p_productos,'.'),p_fiado,'Fiado',p_usuario);
  INSERT INTO Alertas(tipo,descripcion,id_referencia,tabla_referencia,id_usuarios_destino)
  VALUES('nuevo_fiado',CONCAT('El cliente ',COALESCE(v_nombre,CONCAT('Cliente #',p_usuario)),' registró un fiado por $',p_total,': ',p_productos,'.'),p_fiado,'Fiado',NULL);
END$$

DELIMITER ;
