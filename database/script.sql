-- ========================================================================
-- SCRIPT COMPLETO - BASE DE DATOS E-COMMERCE DE POLOS DEPORTIVOS
-- Motor: SQL Server (SSMS Compatible)
-- ========================================================================

-- Eliminar base de datos si existe (para desarrollo)
IF DB_ID('B2C_ECommerce') IS NOT NULL
BEGIN
    ALTER DATABASE B2C_ECommerce SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE B2C_ECommerce;
END
GO

-- Crear base de datos
CREATE DATABASE B2C_ECommerce;
GO

USE B2C_ECommerce;
GO

-- ========================================================================
-- TABLA 1: USUARIOS (Clientes y Administradores)
-- ========================================================================
CREATE TABLE Usuarios (
    id              INT IDENTITY(1,1)   PRIMARY KEY,
    nombre          VARCHAR(100)        NOT NULL,
    email           VARCHAR(150)        NOT NULL UNIQUE,
    password_hash   VARCHAR(255)        NOT NULL,
    telefono        VARCHAR(20)         NULL,
    direccion       TEXT                NULL,
    rol             VARCHAR(20)         NOT NULL DEFAULT 'cliente'
                        CHECK (rol IN ('cliente', 'administrador')),
    activo          BIT                 NOT NULL DEFAULT 1,
    fecha_registro  DATETIME            NOT NULL DEFAULT GETDATE()
);
GO

-- ========================================================================
-- TABLA 2: CATEGORIAS
-- ========================================================================
CREATE TABLE Categorias (
    id          INT IDENTITY(1,1)   PRIMARY KEY,
    nombre      VARCHAR(100)        NOT NULL,
    descripcion TEXT                NULL,
    activo      BIT                 NOT NULL DEFAULT 1
);
GO

-- ========================================================================
-- TABLA 3: TALLAS
-- ========================================================================
CREATE TABLE Tallas (
    id      INT IDENTITY(1,1)   PRIMARY KEY,
    nombre  VARCHAR(10)         NOT NULL UNIQUE
);
GO

-- ========================================================================
-- TABLA 4: COLORES
-- ========================================================================
CREATE TABLE Colores (
    id          INT IDENTITY(1,1)   PRIMARY KEY,
    nombre      VARCHAR(50)         NOT NULL,
    codigo_hex  VARCHAR(7)          NOT NULL
);
GO

-- ========================================================================
-- TABLA 5: PRODUCTOS
-- ========================================================================
CREATE TABLE Productos (
    id              INT IDENTITY(1,1)   PRIMARY KEY,
    nombre          VARCHAR(200)        NOT NULL,
    descripcion     TEXT                NULL,
    precio          DECIMAL(10,2)       NOT NULL CHECK (precio > 0),
    stock           INT                 NOT NULL DEFAULT 0 CHECK (stock >= 0),
    categoria_id    INT                 NOT NULL,
    destacado       BIT                 NOT NULL DEFAULT 0,
    activo          BIT                 NOT NULL DEFAULT 1,
    fecha_creacion  DATETIME            NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Productos_Categoria
        FOREIGN KEY (categoria_id) REFERENCES Categorias(id)
);
GO

-- ========================================================================
-- TABLA 6: PRODUCTO_TALLAS (Relacion Muchos a Muchos con stock por talla)
-- ========================================================================
CREATE TABLE ProductoTallas (
    producto_id     INT NOT NULL,
    talla_id        INT NOT NULL,
    stock_talla     INT NOT NULL DEFAULT 0 CHECK (stock_talla >= 0),

    CONSTRAINT PK_ProductoTallas
        PRIMARY KEY (producto_id, talla_id),

    CONSTRAINT FK_PT_Producto
        FOREIGN KEY (producto_id) REFERENCES Productos(id) ON DELETE CASCADE,

    CONSTRAINT FK_PT_Talla
        FOREIGN KEY (talla_id) REFERENCES Tallas(id)
);
GO

-- ========================================================================
-- TABLA 7: PRODUCTO_COLORES (Relacion Muchos a Muchos)
-- ========================================================================
CREATE TABLE ProductoColores (
    producto_id     INT NOT NULL,
    color_id        INT NOT NULL,

    CONSTRAINT PK_ProductoColores
        PRIMARY KEY (producto_id, color_id),

    CONSTRAINT FK_PC_Producto
        FOREIGN KEY (producto_id) REFERENCES Productos(id) ON DELETE CASCADE,

    CONSTRAINT FK_PC_Color
        FOREIGN KEY (color_id) REFERENCES Colores(id)
);
GO

-- ========================================================================
-- TABLA 8: PRODUCTO_IMAGENES (Soportar multiples URLs por producto)
-- ========================================================================
CREATE TABLE ProductoImagenes (
    id          INT IDENTITY(1,1)   PRIMARY KEY,
    producto_id INT                 NOT NULL,
    url         VARCHAR(500)        NOT NULL,
    orden       INT                 NOT NULL DEFAULT 0,

    CONSTRAINT FK_PI_Producto
        FOREIGN KEY (producto_id) REFERENCES Productos(id) ON DELETE CASCADE
);
GO

-- ========================================================================
-- TABLA 9: CARRITO (Carrito de compras por usuario)
-- ========================================================================
CREATE TABLE Carrito (
    id              INT IDENTITY(1,1)   PRIMARY KEY,
    usuario_id      INT                 NOT NULL,
    fecha_creacion  DATETIME            NOT NULL DEFAULT GETDATE(),
    activo          BIT                 NOT NULL DEFAULT 1,

    CONSTRAINT FK_Carrito_Usuario
        FOREIGN KEY (usuario_id) REFERENCES Usuarios(id)
);
GO

-- ========================================================================
-- TABLA 10: CARRITO_ITEMS (Items dentro del carrito)
-- ========================================================================
CREATE TABLE CarritoItems (
    id              INT IDENTITY(1,1)   PRIMARY KEY,
    carrito_id      INT                 NOT NULL,
    producto_id     INT                 NOT NULL,
    talla_id        INT                 NULL,
    color_id        INT                 NULL,
    cantidad        INT                 NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2)       NOT NULL CHECK (precio_unitario >= 0),

    CONSTRAINT FK_CI_Carrito
        FOREIGN KEY (carrito_id) REFERENCES Carrito(id) ON DELETE CASCADE,

    CONSTRAINT FK_CI_Producto
        FOREIGN KEY (producto_id) REFERENCES Productos(id),

    CONSTRAINT FK_CI_Talla
        FOREIGN KEY (talla_id) REFERENCES Tallas(id),

    CONSTRAINT FK_CI_Color
        FOREIGN KEY (color_id) REFERENCES Colores(id)
);
GO

-- ========================================================================
-- TABLA 11: PEDIDOS (Ordenes de compra con estado de pasarela de pagos)
-- ========================================================================
CREATE TABLE Pedidos (
    id                  INT IDENTITY(1,1)   PRIMARY KEY,
    usuario_id          INT                 NOT NULL,
    fecha_pedido        DATETIME            NOT NULL DEFAULT GETDATE(),
    total               DECIMAL(10,2)       NOT NULL CHECK (total >= 0),
    estado              VARCHAR(30)         NOT NULL DEFAULT 'pendiente'
                            CHECK (estado IN (
                                'pendiente', 'confirmado', 'en_proceso',
                                'enviado', 'entregado', 'cancelado'
                            )),
    estado_pago         VARCHAR(30)         NOT NULL DEFAULT 'pendiente'
                            CHECK (estado_pago IN (
                                'pendiente', 'procesando', 'pagado',
                                'reembolsado', 'fallido'
                            )),
    metodo_pago         VARCHAR(50)         NULL,
    id_transaccion      VARCHAR(255)        NULL,
    direccion_envio     TEXT                NOT NULL,
    notas               TEXT                NULL,
    fecha_actualizacion DATETIME            NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Pedidos_Usuario
        FOREIGN KEY (usuario_id) REFERENCES Usuarios(id)
);
GO

-- ========================================================================
-- TABLA 12: DETALLE_PEDIDOS (Lineas de cada pedido)
-- ========================================================================
CREATE TABLE DetallePedidos (
    id              INT IDENTITY(1,1)   PRIMARY KEY,
    pedido_id       INT                 NOT NULL,
    producto_id     INT                 NOT NULL,
    talla_id        INT                 NULL,
    color_id        INT                 NULL,
    cantidad        INT                 NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2)       NOT NULL CHECK (precio_unitario >= 0),
    subtotal        DECIMAL(10,2)       NOT NULL CHECK (subtotal >= 0),

    CONSTRAINT FK_DP_Pedido
        FOREIGN KEY (pedido_id) REFERENCES Pedidos(id) ON DELETE CASCADE,

    CONSTRAINT FK_DP_Producto
        FOREIGN KEY (producto_id) REFERENCES Productos(id),

    CONSTRAINT FK_DP_Talla
        FOREIGN KEY (talla_id) REFERENCES Tallas(id),

    CONSTRAINT FK_DP_Color
        FOREIGN KEY (color_id) REFERENCES Colores(id)
);
GO

-- ========================================================================
-- INDICES PARA OPTIMIZAR RENDIMIENTO
-- ========================================================================
CREATE INDEX IX_Productos_Categoria ON Productos(categoria_id);
CREATE INDEX IX_Productos_Destacado ON Productos(destacado) WHERE destacado = 1;
CREATE INDEX IX_Pedidos_Usuario ON Pedidos(usuario_id);
CREATE INDEX IX_Pedidos_Estado ON Pedidos(estado);
CREATE INDEX IX_Pedidos_Pago ON Pedidos(estado_pago);
CREATE INDEX IX_Carrito_Usuario ON Carrito(usuario_id) WHERE activo = 1;
GO

-- ========================================================================
-- VISTA: Catalogo completo de productos con imagen principal
-- ========================================================================
CREATE VIEW VistaProductos AS
SELECT
    p.id,
    p.nombre,
    p.descripcion,
    p.precio,
    p.stock,
    p.destacado,
    c.nombre AS categoria,
    (SELECT TOP 1 pi.url FROM ProductoImagenes pi WHERE pi.producto_id = p.id ORDER BY pi.orden) AS imagen_principal
FROM Productos p
INNER JOIN Categorias c ON c.id = p.categoria_id
WHERE p.activo = 1;
GO

-- ========================================================================
-- PROCEDIMIENTO: Registrar un pedido desde el carrito
-- ========================================================================
CREATE PROCEDURE sp_ProcesarPedido
    @usuario_id         INT,
    @metodo_pago        VARCHAR(50) = NULL,
    @id_transaccion     VARCHAR(255) = NULL,
    @direccion_envio    TEXT,
    @notas              TEXT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    DECLARE @carrito_id INT, @pedido_id INT, @total DECIMAL(10,2);

    -- Obtener carrito activo del usuario
    SELECT @carrito_id = id FROM Carrito WHERE usuario_id = @usuario_id AND activo = 1;

    IF @carrito_id IS NULL
    BEGIN
        ROLLBACK;
        RAISERROR('No hay un carrito activo para este usuario.', 16, 1);
        RETURN;
    END;

    -- Calcular total
    SELECT @total = SUM(ci.cantidad * ci.precio_unitario)
    FROM CarritoItems ci
    WHERE ci.carrito_id = @carrito_id;

    IF @total IS NULL OR @total = 0
    BEGIN
        ROLLBACK;
        RAISERROR('El carrito esta vacio.', 16, 1);
        RETURN;
    END;

    -- Crear pedido
    INSERT INTO Pedidos (usuario_id, total, estado, estado_pago, metodo_pago, id_transaccion, direccion_envio, notas)
    VALUES (@usuario_id, @total, 'pendiente', 'pendiente', @metodo_pago, @id_transaccion, @direccion_envio, @notas);

    SET @pedido_id = SCOPE_IDENTITY();

    -- Migrar items del carrito al detalle del pedido
    INSERT INTO DetallePedidos (pedido_id, producto_id, talla_id, color_id, cantidad, precio_unitario, subtotal)
    SELECT
        @pedido_id,
        ci.producto_id,
        ci.talla_id,
        ci.color_id,
        ci.cantidad,
        ci.precio_unitario,
        ci.cantidad * ci.precio_unitario
    FROM CarritoItems ci
    WHERE ci.carrito_id = @carrito_id;

    -- Descontar stock
    UPDATE p SET p.stock = p.stock - ci.cantidad
    FROM Productos p
    INNER JOIN CarritoItems ci ON ci.producto_id = p.id
    WHERE ci.carrito_id = @carrito_id;

    -- Desactivar carrito
    UPDATE Carrito SET activo = 0 WHERE id = @carrito_id;

    COMMIT;

    SELECT @pedido_id AS pedido_id;
END;
GO

-- ========================================================================
-- INSERCION DE DATOS DE PRUEBA
-- ========================================================================

-- ======== USUARIOS ========
INSERT INTO Usuarios (nombre, email, password_hash, telefono, direccion, rol) VALUES
('Carlos Mendez', 'carlos@email.com', '$2b$10$HashPlaceholderAdmin1', '999111222', 'Av. Principal 123, Lima', 'cliente'),
('Maria Torres', 'maria@email.com', '$2b$10$HashPlaceholderCliente2', '999333444', 'Jr. Las Flores 456, Arequipa', 'cliente'),
('Admin Sistema', 'admin@b2c.com', '$2b$10$HashPlaceholderAdmin3', '999555666', 'Oficina Central, Lima', 'administrador');
GO

-- ======== CATEGORIAS ========
INSERT INTO Categorias (nombre, descripcion) VALUES
('Polos Deportivos', 'Polos para entrenamiento y uso diario'),
('Polos Premium', 'Polos de alta calidad con tejido especial'),
('Polos Clasicos', 'Polos de corte clasico y colores solidos'),
('Polos Estampados', 'Polos con diseños y logos estampados'),
('Polos Thermal', 'Polos termicos para clima frio');
GO

-- ======== TALLAS ========
INSERT INTO Tallas (nombre) VALUES ('XS'), ('S'), ('M'), ('L'), ('XL'), ('XXL');
GO

-- ======== COLORES ========
INSERT INTO Colores (nombre, codigo_hex) VALUES
('Negro', '#000000'),
('Blanco', '#FFFFFF'),
('Azul Marino', '#1B2A4A'),
('Rojo', '#CC0000'),
('Gris Oscuro', '#4A4A4A'),
('Verde', '#2E7D32'),
('Azul Celeste', '#4FC3F7'),
('Naranja', '#FF6F00');
GO

-- ======== PRODUCTOS ========
INSERT INTO Productos (nombre, descripcion, precio, stock, categoria_id, destacado) VALUES
('Polo Deportivo DryFit Negro', 'Polo transpirable de secado rapido. Ideal para entrenamiento intenso. Tejido elastico en mangas.', 49.90, 200, 1, 1),
('Polo Deportivo Premium Blanco', 'Polo premium con proteccion UV 50+. Costuras planas antirrozaduras.', 69.90, 150, 2, 1),
('Polo Clasico Azul Marino', 'Polo de corte clasico en algodon pima. Perfecto para uso diario.', 39.90, 300, 3, 0),
('Polo Estampado Flama Rojo', 'Polo con estampado degradado llama. Look audaz y moderno.', 54.90, 100, 4, 1),
('Polo Thermal Negro', 'Polo termico con forro interior cepillado. Ideal para clima frio.', 79.90, 120, 5, 0),
('Polo Deportivo Gris', 'Polo deportivo con paneles de malla para ventilacion. Costuras planas.', 44.90, 180, 1, 1),
('Polo Premium Azul Celeste', 'Polo premium con tejido jersey de algodon organico. Cuello reforzado.', 59.90, 90, 2, 0),
('Polo Estampado Geometrico Verde', 'Polo con estampado geometrico moderno. Fresco y ligero.', 49.90, 80, 4, 0),
('Polo Clasico Rojo', 'Polo clasico rojo con botones tono a tono. Algodon 100%.', 34.90, 250, 3, 0),
('Polo Thermal Naranja', 'Polo termico con tecnologia de retencion de calor. Alta visibilidad.', 84.90, 60, 5, 1);
GO

-- ======== PRODUCTO_TALLAS ========
INSERT INTO ProductoTallas (producto_id, talla_id, stock_talla) VALUES
(1, 2, 40), (1, 3, 60), (1, 4, 60), (1, 5, 40),
(2, 2, 30), (2, 3, 50), (2, 4, 50), (2, 5, 20),
(3, 1, 50), (3, 2, 60), (3, 3, 80), (3, 4, 70), (3, 5, 40),
(4, 2, 25), (4, 3, 35), (4, 4, 30), (4, 5, 10),
(5, 3, 40), (5, 4, 50), (5, 5, 30),
(6, 2, 40), (6, 3, 60), (6, 4, 50), (6, 5, 30),
(7, 2, 20), (7, 3, 35), (7, 4, 25), (7, 5, 10),
(8, 2, 20), (8, 3, 30), (8, 4, 20), (8, 5, 10),
(9, 1, 40), (9, 2, 60), (9, 3, 70), (9, 4, 50), (9, 5, 30),
(10, 3, 20), (10, 4, 25), (10, 5, 15);
GO

-- ======== PRODUCTO_COLORES ========
INSERT INTO ProductoColores (producto_id, color_id) VALUES
(1, 1), (1, 4),
(2, 2), (2, 1),
(3, 3), (3, 2),
(4, 4), (4, 8),
(5, 1), (5, 5),
(6, 5), (6, 2), (6, 6),
(7, 7), (7, 2),
(8, 6), (8, 1),
(9, 4), (9, 2), (9, 3),
(10, 8), (10, 1);
GO

-- ======== PRODUCTO_IMAGENES ========
-- URLs reales de Picsum (servicio gratuito y confiable de imagenes placeholder)
INSERT INTO ProductoImagenes (producto_id, url, orden) VALUES
-- Producto 1: Polo Deportivo DryFit Negro
(1, 'https://picsum.photos/seed/polo-deportivo-negro-1/600/600', 1),
(1, 'https://picsum.photos/seed/polo-deportivo-negro-2/600/600', 2),
-- Producto 2: Polo Premium Blanco
(2, 'https://picsum.photos/seed/polo-premium-blanco-1/600/600', 1),
(2, 'https://picsum.photos/seed/polo-premium-blanco-2/600/600', 2),
-- Producto 3: Polo Clasico Azul Marino
(3, 'https://picsum.photos/seed/polo-clasico-azul-1/600/600', 1),
(3, 'https://picsum.photos/seed/polo-clasico-azul-2/600/600', 2),
-- Producto 4: Polo Estampado Flama Rojo
(4, 'https://picsum.photos/seed/polo-estampado-rojo-1/600/600', 1),
(4, 'https://picsum.photos/seed/polo-estampado-rojo-2/600/600', 2),
-- Producto 5: Polo Thermal Negro
(5, 'https://picsum.photos/seed/polo-thermal-negro-1/600/600', 1),
(5, 'https://picsum.photos/seed/polo-thermal-negro-2/600/600', 2),
-- Producto 6: Polo Deportivo Gris
(6, 'https://picsum.photos/seed/polo-deportivo-gris-1/600/600', 1),
(6, 'https://picsum.photos/seed/polo-deportivo-gris-2/600/600', 2),
-- Producto 7: Polo Premium Azul Celeste
(7, 'https://picsum.photos/seed/polo-premium-celeste-1/600/600', 1),
(7, 'https://picsum.photos/seed/polo-premium-celeste-2/600/600', 2),
-- Producto 8: Polo Estampado Geometrico Verde
(8, 'https://picsum.photos/seed/polo-geometrico-verde-1/600/600', 1),
(8, 'https://picsum.photos/seed/polo-geometrico-verde-2/600/600', 2),
-- Producto 9: Polo Clasico Rojo
(9, 'https://picsum.photos/seed/polo-clasico-rojo-1/600/600', 1),
(9, 'https://picsum.photos/seed/polo-clasico-rojo-2/600/600', 2),
-- Producto 10: Polo Thermal Naranja
(10, 'https://picsum.photos/seed/polo-thermal-naranja-1/600/600', 1),
(10, 'https://picsum.photos/seed/polo-thermal-naranja-2/600/600', 2);
GO

-- ======== CARRITO (Ejemplo: carrito activo para el usuario 1) ========
INSERT INTO Carrito (usuario_id, activo) VALUES (1, 1);
GO

INSERT INTO CarritoItems (carrito_id, producto_id, talla_id, color_id, cantidad, precio_unitario) VALUES
(1, 1, 3, 1, 2, 49.90),
(1, 4, 4, 4, 1, 54.90);
GO

-- ========================================================================
-- CONSULTAS DE VERIFICACION
-- ========================================================================

-- Ver catalogo completo
-- SELECT * FROM VistaProductos;

-- Ver productos por categoria
-- SELECT c.nombre AS categoria, COUNT(p.id) AS total_productos
-- FROM Categorias c
-- LEFT JOIN Productos p ON p.categoria_id = c.id
-- GROUP BY c.nombre;

-- Ver stock por talla de un producto
-- SELECT pr.nombre, t.nombre AS talla, pt.stock_talla
-- FROM ProductoTallas pt
-- INNER JOIN Productos pr ON pr.id = pt.producto_id
-- INNER JOIN Tallas t ON t.id = pt.talla_id
-- ORDER BY pr.nombre, t.nombre;
GO
