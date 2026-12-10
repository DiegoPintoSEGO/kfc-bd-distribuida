/* >>> OPCIONAL (no está en el orden de ejecución): solo sirve para ACTUALIZAR el catálogo más adelante.
       Revisado: corregidos textos dañados (pequeñas, SÁNDUCHE, PORCIÓN). Se ejecuta en cada base por separado. <<< */
/* ============================================================================
   01b_catalogo_kfc_completo.sql
   Inserta/actualiza en SQL Server todas las categorias y productos del Kiosko
   KFC Ecuador (incluyendo Menu Doom, Chicky Lunch, Cupones y Extras).
   Es idempotente y mantiene intactos los IDs 1..29 usados en facturas historicas.
   ============================================================================ */
SET NOCOUNT ON;
GO

IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'REWARDS'))
    UPDATE dbo.CATEGORIA SET slug = N'rewards', imagen_url = N'/images/categories/rewards.webp', orden_visual = 1, activa = 1 WHERE UPPER(nombre) = UPPER(N'REWARDS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'REWARDS', 1, N'rewards', N'/images/categories/rewards.webp', 1);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'))
    UPDATE dbo.CATEGORIA SET slug = N'menu-doom', imagen_url = N'/images/categories/menu-doom.webp', orden_visual = 2, activa = 1 WHERE UPPER(nombre) = UPPER(N'MENU DOOM');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'MENU DOOM', 1, N'menu-doom', N'/images/categories/menu-doom.webp', 2);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS TODOS LOS DIAS'))
    UPDATE dbo.CATEGORIA SET slug = N'alitas-todos-los-dias', imagen_url = N'/images/categories/alitas-todos-los-dias.webp', orden_visual = 3, activa = 1 WHERE UPPER(nombre) = UPPER(N'ALITAS TODOS LOS DIAS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'ALITAS TODOS LOS DIAS', 1, N'alitas-todos-los-dias', N'/images/categories/alitas-todos-los-dias.webp', 3);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS'))
    UPDATE dbo.CATEGORIA SET slug = N'los-mas-vendidos', imagen_url = N'/images/categories/los-mas-vendidos.webp', orden_visual = 4, activa = 1 WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'LOS MAS VENDIDOS', 1, N'los-mas-vendidos', N'/images/categories/los-mas-vendidos.webp', 4);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'))
    UPDATE dbo.CATEGORIA SET slug = N'festines-y-presas-solas', imagen_url = N'/images/categories/festines-y-presas-solas.webp', orden_visual = 5, activa = 1 WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'FESTINES Y PRESAS SOLAS', 1, N'festines-y-presas-solas', N'/images/categories/festines-y-presas-solas.webp', 5);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PARA COMPARTIR 2 O 3 PERSONAS'))
    UPDATE dbo.CATEGORIA SET slug = N'para-compartir-2-o-3-personas', imagen_url = N'/images/categories/para-compartir-2-o-3-personas.webp', orden_visual = 6, activa = 1 WHERE UPPER(nombre) = UPPER(N'PARA COMPARTIR 2 O 3 PERSONAS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'PARA COMPARTIR 2 O 3 PERSONAS', 1, N'para-compartir-2-o-3-personas', N'/images/categories/para-compartir-2-o-3-personas.webp', 6);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'BOXES'))
    UPDATE dbo.CATEGORIA SET slug = N'boxes', imagen_url = N'/images/categories/boxes.webp', orden_visual = 7, activa = 1 WHERE UPPER(nombre) = UPPER(N'BOXES');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'BOXES', 1, N'boxes', N'/images/categories/boxes.webp', 7);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'))
    UPDATE dbo.CATEGORIA SET slug = N'combos', imagen_url = N'/images/categories/combos.webp', orden_visual = 8, activa = 1 WHERE UPPER(nombre) = UPPER(N'COMBOS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'COMBOS', 1, N'combos', N'/images/categories/combos.webp', 8);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'))
    UPDATE dbo.CATEGORIA SET slug = N'hamburguesas-y-twisters', imagen_url = N'/images/categories/hamburguesas-y-twisters.webp', orden_visual = 9, activa = 1 WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'HAMBURGUESAS Y TWISTERS', 1, N'hamburguesas-y-twisters', N'/images/categories/hamburguesas-y-twisters.webp', 9);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'))
    UPDATE dbo.CATEGORIA SET slug = N'alitas-popcorn-y-strips', imagen_url = N'/images/categories/alitas-popcorn-y-strips.webp', orden_visual = 10, activa = 1 WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'ALITAS, POPCORN Y STRIPS', 1, N'alitas-popcorn-y-strips', N'/images/categories/alitas-popcorn-y-strips.webp', 10);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'WOW BOXES'))
    UPDATE dbo.CATEGORIA SET slug = N'wow-boxes', imagen_url = N'/images/categories/wow-boxes.webp', orden_visual = 11, activa = 1 WHERE UPPER(nombre) = UPPER(N'WOW BOXES');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'WOW BOXES', 1, N'wow-boxes', N'/images/categories/wow-boxes.webp', 11);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'))
    UPDATE dbo.CATEGORIA SET slug = N'complementos', imagen_url = N'/images/categories/complementos.webp', orden_visual = 12, activa = 1 WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'COMPLEMENTOS', 1, N'complementos', N'/images/categories/complementos.webp', 12);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'POSTRES Y HELADOS'))
    UPDATE dbo.CATEGORIA SET slug = N'postres-y-helados', imagen_url = N'/images/categories/postres-y-helados.webp', orden_visual = 13, activa = 1 WHERE UPPER(nombre) = UPPER(N'POSTRES Y HELADOS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'POSTRES Y HELADOS', 1, N'postres-y-helados', N'/images/categories/postres-y-helados.webp', 13);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PONTE PILAS'))
    UPDATE dbo.CATEGORIA SET slug = N'ponte-pilas', imagen_url = N'/images/categories/ponte-pilas.webp', orden_visual = 14, activa = 1 WHERE UPPER(nombre) = UPPER(N'PONTE PILAS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'PONTE PILAS', 1, N'ponte-pilas', N'/images/categories/ponte-pilas.webp', 14);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CHICKY LUNCH'))
    UPDATE dbo.CATEGORIA SET slug = N'chicky-lunch', imagen_url = N'/images/categories/chicky-lunch.webp', orden_visual = 15, activa = 1 WHERE UPPER(nombre) = UPPER(N'CHICKY LUNCH');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'CHICKY LUNCH', 1, N'chicky-lunch', N'/images/categories/chicky-lunch.webp', 15);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CYBER MONDAY'))
    UPDATE dbo.CATEGORIA SET slug = N'cyber-monday', imagen_url = N'/images/categories/para-compartir-2-o-3-personas.webp', orden_visual = 2, activa = 1 WHERE UPPER(nombre) = UPPER(N'CYBER MONDAY');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'CYBER MONDAY', 1, N'cyber-monday', N'/images/categories/para-compartir-2-o-3-personas.webp', 2);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CUPONES APP'))
    UPDATE dbo.CATEGORIA SET slug = N'cupones-app', imagen_url = N'/images/categories/para-compartir-2-o-3-personas.webp', orden_visual = 90, activa = 1 WHERE UPPER(nombre) = UPPER(N'CUPONES APP');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'CUPONES APP', 1, N'cupones-app', N'/images/categories/para-compartir-2-o-3-personas.webp', 90);
GO
IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'EXTRAS Y AGRANDADOS'))
    UPDATE dbo.CATEGORIA SET slug = N'extras-y-agrandados', imagen_url = N'/images/extras/mejora-tu-combo-mega-agrandado.webp', orden_visual = 91, activa = 1 WHERE UPPER(nombre) = UPPER(N'EXTRAS Y AGRANDADOS');
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES (N'EXTRAS Y AGRANDADOS', 1, N'extras-y-agrandados', N'/images/extras/mejora-tu-combo-mega-agrandado.webp', 91);
GO
DECLARE @catId_281252 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281252 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281252' OR UPPER(nombre) = UPPER(N'DOOM FIZZ'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281252,
            descripcion = N'SODA SABOR MANZANA VERDE CON BUBBLES DE ARANDANOS',
            precio = 2.25,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281252',
            imagen_url = N'/images/products/281252-doom-fizz.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281252' OR UPPER(nombre) = UPPER(N'DOOM FIZZ');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281252, N'DOOM FIZZ', N'SODA SABOR MANZANA VERDE CON BUBBLES DE ARANDANOS', 2.25, 1, 1, N'281252', N'/images/products/281252-doom-fizz.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281255 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281255 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281255' OR UPPER(nombre) = UPPER(N'FESTIN DOOM XL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281255,
            descripcion = N'11 PRESAS + 10 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES',
            precio = 27.99,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281255',
            imagen_url = N'/images/products/281255-festin-doom-xl.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281255' OR UPPER(nombre) = UPPER(N'FESTIN DOOM XL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281255, N'FESTIN DOOM XL', N'11 PRESAS + 10 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES', 27.99, 1, 1, N'281255', N'/images/products/281255-festin-doom-xl.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281248 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281248 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281248' OR UPPER(nombre) = UPPER(N'FESTIN DOOM'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281248,
            descripcion = N'9 PRESAS + 8 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES',
            precio = 24.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281248',
            imagen_url = N'/images/products/281248-festin-doom.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281248' OR UPPER(nombre) = UPPER(N'FESTIN DOOM');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281248, N'FESTIN DOOM', N'9 PRESAS + 8 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES', 24.50, 1, 1, N'281248', N'/images/products/281248-festin-doom.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281249 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281249 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281249' OR UPPER(nombre) = UPPER(N'DOOM PARTE Y COMPARTE'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281249,
            descripcion = N'4 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL + 1 COLECCIONABLE DOOM',
            precio = 16.99,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281249',
            imagen_url = N'/images/products/281249-doom-parte-y-comparte.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281249' OR UPPER(nombre) = UPPER(N'DOOM PARTE Y COMPARTE');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281249, N'DOOM PARTE Y COMPARTE', N'4 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL + 1 COLECCIONABLE DOOM', 16.99, 1, 1, N'281249', N'/images/products/281249-doom-parte-y-comparte.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281537 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281537 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281537' OR UPPER(nombre) = UPPER(N'DOOM BURGER + DOOM FIZZ'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281537,
            descripcion = N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 DOOM FIZZ',
            precio = 6.99,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281537',
            imagen_url = N'/images/products/281537-doom-burger-doom-fizz.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281537' OR UPPER(nombre) = UPPER(N'DOOM BURGER + DOOM FIZZ');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281537, N'DOOM BURGER + DOOM FIZZ', N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 DOOM FIZZ', 6.99, 1, 1, N'281537', N'/images/products/281537-doom-burger-doom-fizz.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281253 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281253 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281253' OR UPPER(nombre) = UPPER(N'DOOM BIG BOX'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281253,
            descripcion = N'1 DOOM BURGER + 3 ALITAS PICANTES + 1 PAPA FRITA REG + 1 BEBIDA REG + 1 HELADO JR DE MORA + 1 SALSA 2 OZ.',
            precio = 7.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281253',
            imagen_url = N'/images/products/281253-doom-big-box.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281253' OR UPPER(nombre) = UPPER(N'DOOM BIG BOX');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281253, N'DOOM BIG BOX', N'1 DOOM BURGER + 3 ALITAS PICANTES + 1 PAPA FRITA REG + 1 BEBIDA REG + 1 HELADO JR DE MORA + 1 SALSA 2 OZ.', 7.50, 1, 1, N'281253', N'/images/products/281253-doom-big-box.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_268251 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_268251 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'268251' OR UPPER(nombre) = UPPER(N'DOOM STRIPS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_268251,
            descripcion = N'4 CRISPY STRIPS + 1 PAPA REG + 1 BEBIDA REG + 1 SALSA INDIVIDUAL',
            precio = 5.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'268251',
            imagen_url = N'/images/products/268251-doom-strips.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'268251' OR UPPER(nombre) = UPPER(N'DOOM STRIPS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_268251, N'DOOM STRIPS', N'4 CRISPY STRIPS + 1 PAPA REG + 1 BEBIDA REG + 1 SALSA INDIVIDUAL', 5.50, 1, 1, N'268251', N'/images/products/268251-doom-strips.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281250 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281250 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281250' OR UPPER(nombre) = UPPER(N'DOOM BURGER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281250,
            descripcion = N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 BEBIDA REG',
            precio = 5.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281250',
            imagen_url = N'/images/products/281250-doom-burger.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281250' OR UPPER(nombre) = UPPER(N'DOOM BURGER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281250, N'DOOM BURGER', N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 BEBIDA REG', 5.50, 1, 1, N'281250', N'/images/products/281250-doom-burger.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_281256 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_281256 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281256' OR UPPER(nombre) = UPPER(N'DOOM BURGER SOLA'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281256,
            descripcion = N'1 DOOM BURGER SOLA',
            precio = 4.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'281256',
            imagen_url = N'/images/products/281256-doom-burger-sola.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281256' OR UPPER(nombre) = UPPER(N'DOOM BURGER SOLA');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281256, N'DOOM BURGER SOLA', N'1 DOOM BURGER SOLA', 4.50, 1, 1, N'281256', N'/images/products/281256-doom-burger-sola.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_268243 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_268243 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'268243' OR UPPER(nombre) = UPPER(N'SALSA INDIVIDUAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_268243,
            descripcion = N'SALSA INDIVIDUAL',
            precio = 1.25,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'268243',
            imagen_url = N'/images/products/268243-salsa-individual.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'268243' OR UPPER(nombre) = UPPER(N'SALSA INDIVIDUAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_268243, N'SALSA INDIVIDUAL', N'SALSA INDIVIDUAL', 1.25, 1, 1, N'268243', N'/images/products/268243-salsa-individual.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_268245 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'MENU DOOM'));
IF @catId_268245 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'268245' OR UPPER(nombre) = UPPER(N'SALSA FAMILIAR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_268245,
            descripcion = N'SALSA FAMILIAR',
            precio = 2.50,
            precio_anterior = NULL,
            badge = N'AVENGERS DOOMSDAY',
            codigo_externo = N'268245',
            imagen_url = N'/images/products/268245-salsa-familiar.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'268245' OR UPPER(nombre) = UPPER(N'SALSA FAMILIAR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_268245, N'SALSA FAMILIAR', N'SALSA FAMILIAR', 2.50, 1, 1, N'268245', N'/images/products/268245-salsa-familiar.webp', NULL, N'AVENGERS DOOMSDAY');
END
GO
DECLARE @catId_280554 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS TODOS LOS DIAS'));
IF @catId_280554 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'280554' OR UPPER(nombre) = UPPER(N'ALITAS PROMO APP'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_280554,
            descripcion = N'1 ALITA PICANTE',
            precio = 0.39,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'280554',
            imagen_url = N'/images/products/280554-alitas-promo-app.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'280554' OR UPPER(nombre) = UPPER(N'ALITAS PROMO APP');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_280554, N'ALITAS PROMO APP', N'1 ALITA PICANTE', 0.39, 0, 1, N'280554', N'/images/products/280554-alitas-promo-app.webp', NULL, NULL);
END
GO
DECLARE @catId_264657 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS'));
IF @catId_264657 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'264657' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE XL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_264657,
            descripcion = N'4 PRESAS +  4 ALITAS PICANTES + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 2 SUNDAES BROWNIE',
            precio = 14.99,
            precio_anterior = NULL,
            badge = N'EL MAS VENDIDO',
            codigo_externo = N'264657',
            imagen_url = N'/images/products/264657-parte-y-comparte-xl.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'264657' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE XL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_264657, N'PARTE Y COMPARTE XL', N'4 PRESAS +  4 ALITAS PICANTES + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 2 SUNDAES BROWNIE', 14.99, 1, 1, N'264657', N'/images/products/264657-parte-y-comparte-xl.webp', NULL, N'EL MAS VENDIDO');
END
GO
DECLARE @catId_258341 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS'));
IF @catId_258341 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258341' OR UPPER(nombre) = UPPER(N'BIG BOX RECARGADO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258341,
            descripcion = N'2 PRESAS + 2 ALITAS +1 PAPA FRITA REG + 1 ENSALADA DE COL REG + 1 VASO 12OZ + 1 HELADO JR 4 ONZ',
            precio = 6.99,
            precio_anterior = NULL,
            badge = N'EL MAS VENDIDO',
            codigo_externo = N'258341',
            imagen_url = N'/images/products/258341-big-box-recargado.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258341' OR UPPER(nombre) = UPPER(N'BIG BOX RECARGADO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258341, N'BIG BOX RECARGADO', N'2 PRESAS + 2 ALITAS +1 PAPA FRITA REG + 1 ENSALADA DE COL REG + 1 VASO 12OZ + 1 HELADO JR 4 ONZ', 6.99, 1, 1, N'258341', N'/images/products/258341-big-box-recargado.webp', NULL, N'EL MAS VENDIDO');
END
GO
DECLARE @catId_258250 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS'));
IF @catId_258250 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258250' OR UPPER(nombre) = UPPER(N'COMBO IDEAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258250,
            descripcion = N'3 PRESAS + 1 PAPA FRITA REG. + 1 VASO 12 OZ.',
            precio = 6.25,
            precio_anterior = NULL,
            badge = N'EL MAS VENDIDO',
            codigo_externo = N'258250',
            imagen_url = N'/images/products/258250-combo-ideal.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258250' OR UPPER(nombre) = UPPER(N'COMBO IDEAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258250, N'COMBO IDEAL', N'3 PRESAS + 1 PAPA FRITA REG. + 1 VASO 12 OZ.', 6.25, 1, 1, N'258250', N'/images/products/258250-combo-ideal.webp', NULL, N'EL MAS VENDIDO');
END
GO
DECLARE @catId_258882 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'LOS MAS VENDIDOS'));
IF @catId_258882 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258882' OR UPPER(nombre) = UPPER(N'SUPER COMBO 2'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258882,
            descripcion = N'2 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ',
            precio = 5.25,
            precio_anterior = NULL,
            badge = N'EL MAS VENDIDO',
            codigo_externo = N'258882',
            imagen_url = N'/images/products/258882-super-combo-2.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258882' OR UPPER(nombre) = UPPER(N'SUPER COMBO 2');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258882, N'SUPER COMBO 2', N'2 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ', 5.25, 1, 1, N'258882', N'/images/products/258882-super-combo-2.webp', NULL, N'EL MAS VENDIDO');
END
GO
DECLARE @catId_281246 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_281246 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281246' OR UPPER(nombre) = UPPER(N'FESTIN VARIEDAD'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281246,
            descripcion = N'7 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 4 HELADOS JR',
            precio = 22.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'281246',
            imagen_url = N'/images/products/281246-festin-variedad.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281246' OR UPPER(nombre) = UPPER(N'FESTIN VARIEDAD');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281246, N'FESTIN VARIEDAD', N'7 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 4 HELADOS JR', 22.99, 1, 1, N'281246', N'/images/products/281246-festin-variedad.webp', NULL, NULL);
END
GO
DECLARE @catId_273339 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_273339 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'273339' OR UPPER(nombre) = UPPER(N'FESTIN STRIPS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_273339,
            descripcion = N'8 PRESAS + 6 STRIPS + PAPA FRITA GRANDE + SALSA FAMILIAR + BEBIDA FAMILIAR',
            precio = 20.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'273339',
            imagen_url = N'/images/products/273339-festin-strips.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'273339' OR UPPER(nombre) = UPPER(N'FESTIN STRIPS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_273339, N'FESTIN STRIPS', N'8 PRESAS + 6 STRIPS + PAPA FRITA GRANDE + SALSA FAMILIAR + BEBIDA FAMILIAR', 20.99, 1, 1, N'273339', N'/images/products/273339-festin-strips.webp', NULL, NULL);
END
GO
DECLARE @catId_258233 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_258233 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258233' OR UPPER(nombre) = UPPER(N'FESTIN SIN IGUAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258233,
            descripcion = N'9 PRESAS + 1 PAPA FRITA GDE + 1 GASEOSA FAMILIAR',
            precio = 16.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258233',
            imagen_url = N'/images/products/258233-festin-sin-igual.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258233' OR UPPER(nombre) = UPPER(N'FESTIN SIN IGUAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258233, N'FESTIN SIN IGUAL', N'9 PRESAS + 1 PAPA FRITA GDE + 1 GASEOSA FAMILIAR', 16.99, 1, 1, N'258233', N'/images/products/258233-festin-sin-igual.webp', NULL, NULL);
END
GO
DECLARE @catId_258307 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_258307 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258307' OR UPPER(nombre) = UPPER(N'15 PRESAS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258307,
            descripcion = N'15 PRESAS',
            precio = 22.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258307',
            imagen_url = N'/images/products/258307-15-presas.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258307' OR UPPER(nombre) = UPPER(N'15 PRESAS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258307, N'15 PRESAS', N'15 PRESAS', 22.99, 1, 1, N'258307', N'/images/products/258307-15-presas.webp', NULL, NULL);
END
GO
DECLARE @catId_258234 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_258234 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258234' OR UPPER(nombre) = UPPER(N'12 PRESAS KFC'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258234,
            descripcion = N'12 PRESAS',
            precio = 18.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258234',
            imagen_url = N'/images/products/258234-12-presas-kfc.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258234' OR UPPER(nombre) = UPPER(N'12 PRESAS KFC');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258234, N'12 PRESAS KFC', N'12 PRESAS', 18.50, 1, 1, N'258234', N'/images/products/258234-12-presas-kfc.webp', NULL, NULL);
END
GO
DECLARE @catId_258232 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_258232 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258232' OR UPPER(nombre) = UPPER(N'10 PRESAS KFC'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258232,
            descripcion = N'10 Presas',
            precio = 15.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258232',
            imagen_url = N'/images/products/258232-10-presas-kfc.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258232' OR UPPER(nombre) = UPPER(N'10 PRESAS KFC');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258232, N'10 PRESAS KFC', N'10 Presas', 15.99, 1, 1, N'258232', N'/images/products/258232-10-presas-kfc.webp', NULL, NULL);
END
GO
DECLARE @catId_258857 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'FESTINES Y PRESAS SOLAS'));
IF @catId_258857 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258857' OR UPPER(nombre) = UPPER(N'7 PRESAS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258857,
            descripcion = N'7 presas',
            precio = 12.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258857',
            imagen_url = N'/images/products/258857-7-presas.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258857' OR UPPER(nombre) = UPPER(N'7 PRESAS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258857, N'7 PRESAS', N'7 presas', 12.25, 1, 1, N'258857', N'/images/products/258857-7-presas.webp', NULL, NULL);
END
GO
DECLARE @catId_281251 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PARA COMPARTIR 2 O 3 PERSONAS'));
IF @catId_281251 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'281251' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE STRIPS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_281251,
            descripcion = N'6 STRIPS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL',
            precio = 12.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'281251',
            imagen_url = N'/images/products/281251-parte-y-comparte-strips.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'281251' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE STRIPS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_281251, N'PARTE Y COMPARTE STRIPS', N'6 STRIPS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL', 12.99, 1, 1, N'281251', N'/images/products/281251-parte-y-comparte-strips.webp', NULL, NULL);
END
GO
DECLARE @catId_258279 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PARA COMPARTIR 2 O 3 PERSONAS'));
IF @catId_258279 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258279' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE 5 PRESAS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258279,
            descripcion = N'5 presas + 2 papas fritas pequeñas + 2 bebidas',
            precio = 10.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258279',
            imagen_url = N'/images/products/258279-parte-y-comparte-5-presas.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258279' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE 5 PRESAS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258279, N'PARTE Y COMPARTE 5 PRESAS', N'5 presas + 2 papas fritas pequeñas + 2 bebidas', 10.99, 1, 1, N'258279', N'/images/products/258279-parte-y-comparte-5-presas.webp', NULL, NULL);
END
GO
DECLARE @catId_258323 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'BOXES'));
IF @catId_258323 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258323' OR UPPER(nombre) = UPPER(N'BIG BOX GAMER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258323,
            descripcion = N'1 PRESA + 2 ALITAS + 1 PAPA FRITA REG + 1 POPCORN REG + VASO REG + 1 SALSA INDIVIDUAL',
            precio = 6.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258323',
            imagen_url = N'/images/products/258323-big-box-gamer.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258323' OR UPPER(nombre) = UPPER(N'BIG BOX GAMER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258323, N'BIG BOX GAMER', N'1 PRESA + 2 ALITAS + 1 PAPA FRITA REG + 1 POPCORN REG + VASO REG + 1 SALSA INDIVIDUAL', 6.50, 1, 1, N'258323', N'/images/products/258323-big-box-gamer.webp', NULL, NULL);
END
GO
DECLARE @catId_258309 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'BOXES'));
IF @catId_258309 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258309' OR UPPER(nombre) = UPPER(N'BIG BOX ULTRA HELADO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258309,
            descripcion = N'1 RUSTER CON QUESO + 3 ALITAS PICANTES + 1 PAPA FRITA REG. + 1 HELADO JR  4 ONZ + 1 VASO 12 OZ',
            precio = 5.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258309',
            imagen_url = N'/images/products/258309-big-box-ultra-helado.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258309' OR UPPER(nombre) = UPPER(N'BIG BOX ULTRA HELADO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258309, N'BIG BOX ULTRA HELADO', N'1 RUSTER CON QUESO + 3 ALITAS PICANTES + 1 PAPA FRITA REG. + 1 HELADO JR  4 ONZ + 1 VASO 12 OZ', 5.99, 1, 1, N'258309', N'/images/products/258309-big-box-ultra-helado.webp', NULL, NULL);
END
GO
DECLARE @catId_266717 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'BOXES'));
IF @catId_266717 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'266717' OR UPPER(nombre) = UPPER(N'BIG BOX COMPLETO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_266717,
            descripcion = N'2 PRESAS + PAPA FRITA REG + VASO 12 ONZ + 1 HELADO JR 4 ONZ',
            precio = 5.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'266717',
            imagen_url = N'/images/products/266717-big-box-completo.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'266717' OR UPPER(nombre) = UPPER(N'BIG BOX COMPLETO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_266717, N'BIG BOX COMPLETO', N'2 PRESAS + PAPA FRITA REG + VASO 12 ONZ + 1 HELADO JR 4 ONZ', 5.50, 1, 1, N'266717', N'/images/products/266717-big-box-completo.webp', NULL, NULL);
END
GO
DECLARE @catId_258249 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258249 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258249' OR UPPER(nombre) = UPPER(N'COMBO COMPLETO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258249,
            descripcion = N'2 PRESAS + 1 PAPA FRITA REG.  + 1 VASO 12 OZ.',
            precio = 5.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258249',
            imagen_url = N'/images/products/258249-combo-completo.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258249' OR UPPER(nombre) = UPPER(N'COMBO COMPLETO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258249, N'COMBO COMPLETO', N'2 PRESAS + 1 PAPA FRITA REG.  + 1 VASO 12 OZ.', 5.25, 1, 1, N'258249', N'/images/products/258249-combo-completo.webp', NULL, NULL);
END
GO
DECLARE @catId_258456 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258456 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258456' OR UPPER(nombre) = UPPER(N'SUPER COMBO 3'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258456,
            descripcion = N'3 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ',
            precio = 6.35,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258456',
            imagen_url = N'/images/products/258456-super-combo-3.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258456' OR UPPER(nombre) = UPPER(N'SUPER COMBO 3');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258456, N'SUPER COMBO 3', N'3 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ', 6.35, 1, 1, N'258456', N'/images/products/258456-super-combo-3.webp', NULL, NULL);
END
GO
DECLARE @catId_258458 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258458 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258458' OR UPPER(nombre) = UPPER(N'MEGA COMBO 2'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258458,
            descripcion = N'2 PRESAS + 3 ALITAS PICANTES + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + VASO 12 ONZ',
            precio = 6.35,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258458',
            imagen_url = N'/images/products/258458-mega-combo-2.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258458' OR UPPER(nombre) = UPPER(N'MEGA COMBO 2');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258458, N'MEGA COMBO 2', N'2 PRESAS + 3 ALITAS PICANTES + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + VASO 12 ONZ', 6.35, 1, 1, N'258458', N'/images/products/258458-mega-combo-2.webp', NULL, NULL);
END
GO
DECLARE @catId_258300 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258300 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258300' OR UPPER(nombre) = UPPER(N'MEGA COMBO 1 ALITAS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258300,
            descripcion = N'1 PRESA + 3 ALITAS + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)',
            precio = 4.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258300',
            imagen_url = N'/images/products/258300-mega-combo-1-alitas.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258300' OR UPPER(nombre) = UPPER(N'MEGA COMBO 1 ALITAS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258300, N'MEGA COMBO 1 ALITAS', N'1 PRESA + 3 ALITAS + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)', 4.50, 1, 1, N'258300', N'/images/products/258300-mega-combo-1-alitas.webp', NULL, NULL);
END
GO
DECLARE @catId_268434 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_268434 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'268434' OR UPPER(nombre) = UPPER(N'MEGA COMBO VARIADO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_268434,
            descripcion = N'1 PRESA + 2 ALITAS PICANTES + 1 STRIP + ARROZ + MENESTRA + ENSALADA MIXTA + 1 VASO REG',
            precio = 4.75,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'268434',
            imagen_url = N'/images/products/268434-mega-combo-variado.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'268434' OR UPPER(nombre) = UPPER(N'MEGA COMBO VARIADO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_268434, N'MEGA COMBO VARIADO', N'1 PRESA + 2 ALITAS PICANTES + 1 STRIP + ARROZ + MENESTRA + ENSALADA MIXTA + 1 VASO REG', 4.75, 1, 1, N'268434', N'/images/products/268434-mega-combo-variado.webp', NULL, NULL);
END
GO
DECLARE @catId_258858 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258858 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258858' OR UPPER(nombre) = UPPER(N'SUPER COMBO 1'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258858,
            descripcion = N'1 PRESA + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)',
            precio = 3.75,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258858',
            imagen_url = N'/images/products/258858-super-combo-1.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258858' OR UPPER(nombre) = UPPER(N'SUPER COMBO 1');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258858, N'SUPER COMBO 1', N'1 PRESA + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)', 3.75, 1, 1, N'258858', N'/images/products/258858-super-combo-1.webp', NULL, NULL);
END
GO
DECLARE @catId_258853 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258853 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258853' OR UPPER(nombre) = UPPER(N'COMBO ECONOMICO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258853,
            descripcion = N'1 PRESA + 1 PAPA FRITA REG + VASO 12 ONZ + ENSALADA COL PEQ GRATIS',
            precio = 3.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258853',
            imagen_url = N'/images/products/258853-combo-economico.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258853' OR UPPER(nombre) = UPPER(N'COMBO ECONOMICO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258853, N'COMBO ECONOMICO', N'1 PRESA + 1 PAPA FRITA REG + VASO 12 ONZ + ENSALADA COL PEQ GRATIS', 3.50, 1, 1, N'258853', N'/images/products/258853-combo-economico.webp', NULL, NULL);
END
GO
DECLARE @catId_258861 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMBOS'));
IF @catId_258861 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258861' OR UPPER(nombre) = UPPER(N'ENSALADA KFC'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258861,
            descripcion = N'LECHUGA + POP CORN + ZANAHORIA + TOMATE + MAIZ DULCE',
            precio = 2.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258861',
            imagen_url = N'/images/products/258861-ensalada-kfc.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258861' OR UPPER(nombre) = UPPER(N'ENSALADA KFC');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258861, N'ENSALADA KFC', N'LECHUGA + POP CORN + ZANAHORIA + TOMATE + MAIZ DULCE', 2.50, 1, 1, N'258861', N'/images/products/258861-ensalada-kfc.webp', NULL, NULL);
END
GO
DECLARE @catId_258371 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258371 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258371' OR UPPER(nombre) = UPPER(N'COMBO BURGER CRISPY BBQ'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258371,
            descripcion = N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ + PAPA FRITA REG + VASO 12 OZ',
            precio = 6.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258371',
            imagen_url = N'/images/products/258371-combo-burger-crispy-bbq.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258371' OR UPPER(nombre) = UPPER(N'COMBO BURGER CRISPY BBQ');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258371, N'COMBO BURGER CRISPY BBQ', N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ + PAPA FRITA REG + VASO 12 OZ', 6.50, 1, 1, N'258371', N'/images/products/258371-combo-burger-crispy-bbq.webp', NULL, NULL);
END
GO
DECLARE @catId_258327 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258327 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258327' OR UPPER(nombre) = UPPER(N'COMBO BURGER ORIGINAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258327,
            descripcion = N'PECHUGA DE POLLO + QUESO + MAYONESA +  PAPA FRITA REG + VASO 12 OZ',
            precio = 4.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258327',
            imagen_url = N'/images/products/258327-combo-burger-original.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258327' OR UPPER(nombre) = UPPER(N'COMBO BURGER ORIGINAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258327, N'COMBO BURGER ORIGINAL', N'PECHUGA DE POLLO + QUESO + MAYONESA +  PAPA FRITA REG + VASO 12 OZ', 4.99, 1, 1, N'258327', N'/images/products/258327-combo-burger-original.webp', NULL, NULL);
END
GO
DECLARE @catId_258854 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258854 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258854' OR UPPER(nombre) = UPPER(N'COMBO TWISTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258854,
            descripcion = N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA + PAPA FRITA REG + VASO 12 ONZ',
            precio = 4.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258854',
            imagen_url = N'/images/products/258854-combo-twister.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258854' OR UPPER(nombre) = UPPER(N'COMBO TWISTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258854, N'COMBO TWISTER', N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA + PAPA FRITA REG + VASO 12 ONZ', 4.25, 1, 1, N'258854', N'/images/products/258854-combo-twister.webp', NULL, NULL);
END
GO
DECLARE @catId_258499 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258499 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258499' OR UPPER(nombre) = UPPER(N'COMBO RUSTER CON QUESO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258499,
            descripcion = N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA + PAPA FRITA REG + VASO 12 ONZ',
            precio = 3.50,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258499',
            imagen_url = N'/images/products/258499-combo-ruster-con-queso.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258499' OR UPPER(nombre) = UPPER(N'COMBO RUSTER CON QUESO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258499, N'COMBO RUSTER CON QUESO', N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA + PAPA FRITA REG + VASO 12 ONZ', 3.50, 1, 1, N'258499', N'/images/products/258499-combo-ruster-con-queso.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_264586 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_264586 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'264586' OR UPPER(nombre) = UPPER(N'COMBO RUSTER HOT'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_264586,
            descripcion = N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA+ PAPA REG+VASO REG',
            precio = 2.50,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'264586',
            imagen_url = N'/images/products/264586-combo-ruster-hot.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'264586' OR UPPER(nombre) = UPPER(N'COMBO RUSTER HOT');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_264586, N'COMBO RUSTER HOT', N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA+ PAPA REG+VASO REG', 2.50, 1, 1, N'264586', N'/images/products/264586-combo-ruster-hot.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_258422 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258422 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258422' OR UPPER(nombre) = UPPER(N'COMBO RUSTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258422,
            descripcion = N'SÁNDUCHE CON FILETE DE POLLO 60 GR + LECHUGA + MAYONESA + PAPA FRITA REG + VASO 12 ONZ',
            precio = 2.50,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258422',
            imagen_url = N'/images/products/258422-combo-ruster.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258422' OR UPPER(nombre) = UPPER(N'COMBO RUSTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258422, N'COMBO RUSTER', N'SÁNDUCHE CON FILETE DE POLLO 60 GR + LECHUGA + MAYONESA + PAPA FRITA REG + VASO 12 ONZ', 2.50, 1, 1, N'258422', N'/images/products/258422-combo-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_258372 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258372 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258372' OR UPPER(nombre) = UPPER(N'CHICKEN BURGER CRISPY BBQ'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258372,
            descripcion = N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ',
            precio = 5.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258372',
            imagen_url = N'/images/products/258372-chicken-burger-crispy-bbq.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258372' OR UPPER(nombre) = UPPER(N'CHICKEN BURGER CRISPY BBQ');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258372, N'CHICKEN BURGER CRISPY BBQ', N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ', 5.25, 0, 1, N'258372', N'/images/products/258372-chicken-burger-crispy-bbq.webp', NULL, NULL);
END
GO
DECLARE @catId_258326 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258326 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258326' OR UPPER(nombre) = UPPER(N'CHICKEN BURGER ORIGINAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258326,
            descripcion = N'PECHUGA DE POLLO + QUESO + MAYONESA',
            precio = 3.75,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258326',
            imagen_url = N'/images/products/258326-chicken-burger-original.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258326' OR UPPER(nombre) = UPPER(N'CHICKEN BURGER ORIGINAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258326, N'CHICKEN BURGER ORIGINAL', N'PECHUGA DE POLLO + QUESO + MAYONESA', 3.75, 0, 1, N'258326', N'/images/products/258326-chicken-burger-original.webp', NULL, NULL);
END
GO
DECLARE @catId_258855 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258855 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258855' OR UPPER(nombre) = UPPER(N'TWISTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258855,
            descripcion = N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA',
            precio = 2.75,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258855',
            imagen_url = N'/images/products/258855-twister.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258855' OR UPPER(nombre) = UPPER(N'TWISTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258855, N'TWISTER', N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA', 2.75, 0, 1, N'258855', N'/images/products/258855-twister.webp', NULL, NULL);
END
GO
DECLARE @catId_258497 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258497 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258497' OR UPPER(nombre) = UPPER(N'RUSTER CON QUESO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258497,
            descripcion = N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA',
            precio = 2.25,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258497',
            imagen_url = N'/images/products/258497-ruster-con-queso.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258497' OR UPPER(nombre) = UPPER(N'RUSTER CON QUESO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258497, N'RUSTER CON QUESO', N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA', 2.25, 0, 1, N'258497', N'/images/products/258497-ruster-con-queso.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_264585 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_264585 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'264585' OR UPPER(nombre) = UPPER(N'RUSTER HOT'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_264585,
            descripcion = N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA',
            precio = 1.99,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'264585',
            imagen_url = N'/images/products/264585-ruster-hot.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'264585' OR UPPER(nombre) = UPPER(N'RUSTER HOT');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_264585, N'RUSTER HOT', N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA', 1.99, 0, 1, N'264585', N'/images/products/264585-ruster-hot.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_258423 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'HAMBURGUESAS Y TWISTERS'));
IF @catId_258423 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258423' OR UPPER(nombre) = UPPER(N'RUSTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258423,
            descripcion = N'SÁNDUCHE CON FILETE DE POLLO 60 GR +LECHUGA + MAYONESA',
            precio = 1.99,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258423',
            imagen_url = N'/images/products/258423-ruster.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258423' OR UPPER(nombre) = UPPER(N'RUSTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258423, N'RUSTER', N'SÁNDUCHE CON FILETE DE POLLO 60 GR +LECHUGA + MAYONESA', 1.99, 0, 1, N'258423', N'/images/products/258423-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_280285 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_280285 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'280285' OR UPPER(nombre) = UPPER(N'COMBO SNACKS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_280285,
            descripcion = N'2 STRIPS + 4 ALITAS PICANTES + PAPA FRITA REGULAR + SALSA INDIVIDUAL + BEBIDA REGULAR',
            precio = 5.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'280285',
            imagen_url = N'/images/products/280285-combo-snacks.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'280285' OR UPPER(nombre) = UPPER(N'COMBO SNACKS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_280285, N'COMBO SNACKS', N'2 STRIPS + 4 ALITAS PICANTES + PAPA FRITA REGULAR + SALSA INDIVIDUAL + BEBIDA REGULAR', 5.99, 1, 1, N'280285', N'/images/products/280285-combo-snacks.webp', NULL, NULL);
END
GO
DECLARE @catId_272083 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_272083 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'272083' OR UPPER(nombre) = UPPER(N'COMBO ALITAS DIPEO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_272083,
            descripcion = N'8 ALITAS PICANTES + 1 PAPA FRITA REG + 1 VASO REG + 1 SALSA INDIVIDUAL',
            precio = 5.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'272083',
            imagen_url = N'/images/products/272083-combo-alitas-dipeo.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'272083' OR UPPER(nombre) = UPPER(N'COMBO ALITAS DIPEO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_272083, N'COMBO ALITAS DIPEO', N'8 ALITAS PICANTES + 1 PAPA FRITA REG + 1 VASO REG + 1 SALSA INDIVIDUAL', 5.99, 1, 1, N'272083', N'/images/products/272083-combo-alitas-dipeo.webp', NULL, NULL);
END
GO
DECLARE @catId_258303 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258303 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258303' OR UPPER(nombre) = UPPER(N'CONAZO POP CORN'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258303,
            descripcion = N'CONAZO POP CORN + PAPA FRITA REG + VASO 12 ONZ',
            precio = 3.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258303',
            imagen_url = N'/images/products/258303-conazo-pop-corn.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258303' OR UPPER(nombre) = UPPER(N'CONAZO POP CORN');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258303, N'CONAZO POP CORN', N'CONAZO POP CORN + PAPA FRITA REG + VASO 12 ONZ', 3.99, 1, 1, N'258303', N'/images/products/258303-conazo-pop-corn.webp', NULL, NULL);
END
GO
DECLARE @catId_258304 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258304 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258304' OR UPPER(nombre) = UPPER(N'CONAZO 6 ALITAS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258304,
            descripcion = N'CONAZO 6 ALITAS + PAPA FRITA REG + VASO 12 ONZ',
            precio = 4.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258304',
            imagen_url = N'/images/products/258304-conazo-6-alitas.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258304' OR UPPER(nombre) = UPPER(N'CONAZO 6 ALITAS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258304, N'CONAZO 6 ALITAS', N'CONAZO 6 ALITAS + PAPA FRITA REG + VASO 12 ONZ', 4.50, 1, 1, N'258304', N'/images/products/258304-conazo-6-alitas.webp', NULL, NULL);
END
GO
DECLARE @catId_258516 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258516 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258516' OR UPPER(nombre) = UPPER(N'COMBO POPCORN QUESO CHEDDAR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258516,
            descripcion = N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO + VASO REGULAR',
            precio = 4.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258516',
            imagen_url = N'/images/products/258516-combo-popcorn-queso-cheddar.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258516' OR UPPER(nombre) = UPPER(N'COMBO POPCORN QUESO CHEDDAR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258516, N'COMBO POPCORN QUESO CHEDDAR', N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO + VASO REGULAR', 4.25, 1, 1, N'258516', N'/images/products/258516-combo-popcorn-queso-cheddar.webp', NULL, NULL);
END
GO
DECLARE @catId_258263 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258263 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258263' OR UPPER(nombre) = UPPER(N'POP CORN FAMILIAR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258263,
            descripcion = N'POP CORN FAMILIAR',
            precio = 5.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258263',
            imagen_url = N'/images/products/258263-pop-corn-familiar.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258263' OR UPPER(nombre) = UPPER(N'POP CORN FAMILIAR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258263, N'POP CORN FAMILIAR', N'POP CORN FAMILIAR', 5.50, 0, 1, N'258263', N'/images/products/258263-pop-corn-familiar.webp', NULL, NULL);
END
GO
DECLARE @catId_264919 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_264919 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'264919' OR UPPER(nombre) = UPPER(N'POP CORN GRANDE'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_264919,
            descripcion = N'POP CORN GRANDE',
            precio = 1.99,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'264919',
            imagen_url = N'/images/products/264919-pop-corn-grande.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'264919' OR UPPER(nombre) = UPPER(N'POP CORN GRANDE');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_264919, N'POP CORN GRANDE', N'POP CORN GRANDE', 1.99, 0, 1, N'264919', N'/images/products/264919-pop-corn-grande.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_258514 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258514 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258514' OR UPPER(nombre) = UPPER(N'POPCORN QUESO CHEDDAR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258514,
            descripcion = N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO',
            precio = 3.75,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258514',
            imagen_url = N'/images/products/258514-popcorn-queso-cheddar.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258514' OR UPPER(nombre) = UPPER(N'POPCORN QUESO CHEDDAR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258514, N'POPCORN QUESO CHEDDAR', N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO', 3.75, 0, 1, N'258514', N'/images/products/258514-popcorn-queso-cheddar.webp', NULL, NULL);
END
GO
DECLARE @catId_258253 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258253 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258253' OR UPPER(nombre) = UPPER(N'6 ALITAS PICANTES'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258253,
            descripcion = N'6 ALITAS PICANTES',
            precio = 3.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258253',
            imagen_url = N'/images/products/258253-6-alitas-picantes.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258253' OR UPPER(nombre) = UPPER(N'6 ALITAS PICANTES');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258253, N'6 ALITAS PICANTES', N'6 ALITAS PICANTES', 3.99, 0, 1, N'258253', N'/images/products/258253-6-alitas-picantes.webp', NULL, NULL);
END
GO
DECLARE @catId_258860 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258860 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258860' OR UPPER(nombre) = UPPER(N'8 CRISPY STRIPS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258860,
            descripcion = N'8 CRISPY STRIPS',
            precio = 6.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258860',
            imagen_url = N'/images/products/258860-8-crispy-strips.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258860' OR UPPER(nombre) = UPPER(N'8 CRISPY STRIPS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258860, N'8 CRISPY STRIPS', N'8 CRISPY STRIPS', 6.25, 0, 1, N'258860', N'/images/products/258860-8-crispy-strips.webp', NULL, NULL);
END
GO
DECLARE @catId_258859 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'ALITAS, POPCORN Y STRIPS'));
IF @catId_258859 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258859' OR UPPER(nombre) = UPPER(N'4 CRISPY STRIPS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258859,
            descripcion = N'4 CRISPY STRIPS',
            precio = 3.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258859',
            imagen_url = N'/images/products/258859-4-crispy-strips.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258859' OR UPPER(nombre) = UPPER(N'4 CRISPY STRIPS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258859, N'4 CRISPY STRIPS', N'4 CRISPY STRIPS', 3.25, 0, 1, N'258859', N'/images/products/258859-4-crispy-strips.webp', NULL, NULL);
END
GO
DECLARE @catId_258546 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'WOW BOXES'));
IF @catId_258546 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258546' OR UPPER(nombre) = UPPER(N'WOW COMBO KRUNCH'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258546,
            descripcion = N'1 RUSTER + 1 PRESA +  PAPA FRITA REG +  VASO REG',
            precio = 4.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258546',
            imagen_url = N'/images/products/258546-wow-combo-krunch.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258546' OR UPPER(nombre) = UPPER(N'WOW COMBO KRUNCH');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258546, N'WOW COMBO KRUNCH', N'1 RUSTER + 1 PRESA +  PAPA FRITA REG +  VASO REG', 4.99, 1, 1, N'258546', N'/images/products/258546-wow-combo-krunch.webp', NULL, NULL);
END
GO
DECLARE @catId_258492 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'WOW BOXES'));
IF @catId_258492 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258492' OR UPPER(nombre) = UPPER(N'WOW COMBO RUSTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258492,
            descripcion = N'SANDUCHE RUSTER + POP CORN REG + PAPA FRITA REG + VASO REG',
            precio = 4.85,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258492',
            imagen_url = N'/images/products/258492-wow-combo-ruster.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258492' OR UPPER(nombre) = UPPER(N'WOW COMBO RUSTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258492, N'WOW COMBO RUSTER', N'SANDUCHE RUSTER + POP CORN REG + PAPA FRITA REG + VASO REG', 4.85, 1, 1, N'258492', N'/images/products/258492-wow-combo-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_280905 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'WOW BOXES'));
IF @catId_280905 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'280905' OR UPPER(nombre) = UPPER(N'WOW COMBO PRESA POPCORN'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_280905,
            descripcion = N'1  PRESA + POPCORN REG + PAPA FRITA REG + VASO 12 ONZ',
            precio = 3.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'280905',
            imagen_url = N'/images/products/280905-wow-combo-presa-popcorn.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'280905' OR UPPER(nombre) = UPPER(N'WOW COMBO PRESA POPCORN');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_280905, N'WOW COMBO PRESA POPCORN', N'1  PRESA + POPCORN REG + PAPA FRITA REG + VASO 12 ONZ', 3.99, 1, 1, N'280905', N'/images/products/280905-wow-combo-presa-popcorn.webp', NULL, NULL);
END
GO
DECLARE @catId_274168 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_274168 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'274168' OR UPPER(nombre) = UPPER(N'COMBO AROS'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_274168,
            descripcion = N'10 AROS + PAPA FRITA GDE. + SALSA INDIVIDUAL',
            precio = 3.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'274168',
            imagen_url = N'/images/products/274168-combo-aros.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'274168' OR UPPER(nombre) = UPPER(N'COMBO AROS');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_274168, N'COMBO AROS', N'10 AROS + PAPA FRITA GDE. + SALSA INDIVIDUAL', 3.99, 1, 1, N'274168', N'/images/products/274168-combo-aros.webp', NULL, NULL);
END
GO
DECLARE @catId_274170 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_274170 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'274170' OR UPPER(nombre) = UPPER(N'AROS DE CEBOLLA X8'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_274170,
            descripcion = N'8 AROS DE CEBOLLA',
            precio = 1.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'274170',
            imagen_url = N'/images/products/274170-aros-de-cebolla-x8.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'274170' OR UPPER(nombre) = UPPER(N'AROS DE CEBOLLA X8');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_274170, N'AROS DE CEBOLLA X8', N'8 AROS DE CEBOLLA', 1.50, 0, 1, N'274170', N'/images/products/274170-aros-de-cebolla-x8.webp', NULL, NULL);
END
GO
DECLARE @catId_276964 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_276964 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'276964' OR UPPER(nombre) = UPPER(N'AROS DE CEBOLLA X 5'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_276964,
            descripcion = N'5 AROS DE CEBOLLA',
            precio = 0.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'276964',
            imagen_url = N'/images/products/276964-aros-de-cebolla-x-5.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'276964' OR UPPER(nombre) = UPPER(N'AROS DE CEBOLLA X 5');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_276964, N'AROS DE CEBOLLA X 5', N'5 AROS DE CEBOLLA', 0.99, 0, 1, N'276964', N'/images/products/276964-aros-de-cebolla-x-5.webp', NULL, NULL);
END
GO
DECLARE @catId_258517 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258517 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258517' OR UPPER(nombre) = UPPER(N'PAPAS QUESO CHEDDAR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258517,
            descripcion = N'PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO',
            precio = 3.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258517',
            imagen_url = N'/images/products/258517-papas-queso-cheddar.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258517' OR UPPER(nombre) = UPPER(N'PAPAS QUESO CHEDDAR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258517, N'PAPAS QUESO CHEDDAR', N'PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO', 3.25, 0, 1, N'258517', N'/images/products/258517-papas-queso-cheddar.webp', NULL, NULL);
END
GO
DECLARE @catId_258243 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258243 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258243' OR UPPER(nombre) = UPPER(N'PAPA FRITA GRANDE'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258243,
            descripcion = N'PAPA FRITA GRANDE.',
            precio = 2.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258243',
            imagen_url = N'/images/products/258243-papa-frita-grande.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258243' OR UPPER(nombre) = UPPER(N'PAPA FRITA GRANDE');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258243, N'PAPA FRITA GRANDE', N'PAPA FRITA GRANDE.', 2.99, 0, 1, N'258243', N'/images/products/258243-papa-frita-grande.webp', NULL, NULL);
END
GO
DECLARE @catId_258245 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258245 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258245' OR UPPER(nombre) = UPPER(N'PAPA FRITA MEDIANA'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258245,
            descripcion = N'PAPA FRITA MEDIANA',
            precio = 2.25,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258245',
            imagen_url = N'/images/products/258245-papa-frita-mediana.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258245' OR UPPER(nombre) = UPPER(N'PAPA FRITA MEDIANA');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258245, N'PAPA FRITA MEDIANA', N'PAPA FRITA MEDIANA', 2.25, 0, 1, N'258245', N'/images/products/258245-papa-frita-mediana.webp', NULL, NULL);
END
GO
DECLARE @catId_258242 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258242 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258242' OR UPPER(nombre) = UPPER(N'PAPA FRITA CHICA'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258242,
            descripcion = N'PAPA FRITA CHICA',
            precio = 1.60,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258242',
            imagen_url = N'/images/products/258242-papa-frita-chica.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258242' OR UPPER(nombre) = UPPER(N'PAPA FRITA CHICA');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258242, N'PAPA FRITA CHICA', N'PAPA FRITA CHICA', 1.60, 0, 1, N'258242', N'/images/products/258242-papa-frita-chica.webp', NULL, NULL);
END
GO
DECLARE @catId_258237 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258237 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258237' OR UPPER(nombre) = UPPER(N'ENSALADA DE COL GR.'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258237,
            descripcion = N'ENSALADA DE COL GRANDE',
            precio = 2.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258237',
            imagen_url = N'/images/products/258237-ensalada-de-col-gr.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258237' OR UPPER(nombre) = UPPER(N'ENSALADA DE COL GR.');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258237, N'ENSALADA DE COL GR.', N'ENSALADA DE COL GRANDE', 2.50, 0, 1, N'258237', N'/images/products/258237-ensalada-de-col-gr.webp', NULL, NULL);
END
GO
DECLARE @catId_258265 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258265 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258265' OR UPPER(nombre) = UPPER(N'ENSALADA COL MED'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258265,
            descripcion = N'ENSALADA DE COL MEDIANA',
            precio = 1.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258265',
            imagen_url = N'/images/products/258265-ensalada-col-med.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258265' OR UPPER(nombre) = UPPER(N'ENSALADA COL MED');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258265, N'ENSALADA COL MED', N'ENSALADA DE COL MEDIANA', 1.50, 0, 1, N'258265', N'/images/products/258265-ensalada-col-med.webp', NULL, NULL);
END
GO
DECLARE @catId_258238 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258238 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258238' OR UPPER(nombre) = UPPER(N'ENSALADA DE COL PQ.'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258238,
            descripcion = N'ENSALADA DE COL PEQUENA',
            precio = 0.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258238',
            imagen_url = N'/images/products/258238-ensalada-de-col-pq.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258238' OR UPPER(nombre) = UPPER(N'ENSALADA DE COL PQ.');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258238, N'ENSALADA DE COL PQ.', N'ENSALADA DE COL PEQUENA', 0.99, 0, 1, N'258238', N'/images/products/258238-ensalada-de-col-pq.webp', NULL, NULL);
END
GO
DECLARE @catId_258231 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258231 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258231' OR UPPER(nombre) = UPPER(N'GASEOSA 22 ONZ.'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258231,
            descripcion = N'GASEOSA 22 ONZ',
            precio = 1.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258231',
            imagen_url = N'/images/products/258231-gaseosa-22-onz.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258231' OR UPPER(nombre) = UPPER(N'GASEOSA 22 ONZ.');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258231, N'GASEOSA 22 ONZ.', N'GASEOSA 22 ONZ', 1.99, 0, 1, N'258231', N'/images/products/258231-gaseosa-22-onz.webp', NULL, NULL);
END
GO
DECLARE @catId_258230 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258230 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258230' OR UPPER(nombre) = UPPER(N'GASEOSA 15 ONZ.'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258230,
            descripcion = N'Gaseosa de 15 onzas',
            precio = 1.65,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258230',
            imagen_url = N'/images/products/258230-gaseosa-15-onz.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258230' OR UPPER(nombre) = UPPER(N'GASEOSA 15 ONZ.');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258230, N'GASEOSA 15 ONZ.', N'Gaseosa de 15 onzas', 1.65, 0, 1, N'258230', N'/images/products/258230-gaseosa-15-onz.webp', NULL, NULL);
END
GO
DECLARE @catId_258856 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258856 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258856' OR UPPER(nombre) = UPPER(N'AGUA NATURAL'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258856,
            descripcion = N'Agua natural',
            precio = 0.65,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258856',
            imagen_url = N'/images/products/258856-agua-natural.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258856' OR UPPER(nombre) = UPPER(N'AGUA NATURAL');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258856, N'AGUA NATURAL', N'Agua natural', 0.65, 0, 1, N'258856', N'/images/products/258856-agua-natural.webp', NULL, NULL);
END
GO
DECLARE @catId_258246 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258246 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258246' OR UPPER(nombre) = UPPER(N'PORCION ARROZ KFC'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258246,
            descripcion = N'ARROZ KFC',
            precio = 1.30,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258246',
            imagen_url = N'/images/products/258246-porcion-arroz-kfc.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258246' OR UPPER(nombre) = UPPER(N'PORCION ARROZ KFC');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258246, N'PORCION ARROZ KFC', N'ARROZ KFC', 1.30, 0, 1, N'258246', N'/images/products/258246-porcion-arroz-kfc.webp', NULL, NULL);
END
GO
DECLARE @catId_258247 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'COMPLEMENTOS'));
IF @catId_258247 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258247' OR UPPER(nombre) = UPPER(N'PORCION DE MENESTRA'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258247,
            descripcion = N'PORCIÓN MENESTRA KFC',
            precio = 1.30,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258247',
            imagen_url = N'/images/products/258247-porcion-de-menestra.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258247' OR UPPER(nombre) = UPPER(N'PORCION DE MENESTRA');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258247, N'PORCION DE MENESTRA', N'PORCIÓN MENESTRA KFC', 1.30, 0, 1, N'258247', N'/images/products/258247-porcion-de-menestra.webp', NULL, NULL);
END
GO
DECLARE @catId_258365 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'POSTRES Y HELADOS'));
IF @catId_258365 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258365' OR UPPER(nombre) = UPPER(N'AVALANCHA OREO'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258365,
            descripcion = N'AVALANCHA OREO',
            precio = 2.80,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258365',
            imagen_url = N'/images/products/258365-avalancha-oreo.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258365' OR UPPER(nombre) = UPPER(N'AVALANCHA OREO');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258365, N'AVALANCHA OREO', N'AVALANCHA OREO', 2.80, 0, 1, N'258365', N'/images/products/258365-avalancha-oreo.webp', NULL, NULL);
END
GO
DECLARE @catId_280697 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'POSTRES Y HELADOS'));
IF @catId_280697 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'280697' OR UPPER(nombre) = UPPER(N'SUNDAE BROWNIE'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_280697,
            descripcion = N'110 GR DE HELADO SOFT CON BROWNIE TROCEADO Y TOPPING DE MANJAR',
            precio = 1.99,
            precio_anterior = NULL,
            badge = N'NUEVO',
            codigo_externo = N'280697',
            imagen_url = N'/images/products/280697-sundae-brownie.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'280697' OR UPPER(nombre) = UPPER(N'SUNDAE BROWNIE');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_280697, N'SUNDAE BROWNIE', N'110 GR DE HELADO SOFT CON BROWNIE TROCEADO Y TOPPING DE MANJAR', 1.99, 0, 1, N'280697', N'/images/products/280697-sundae-brownie.webp', NULL, N'NUEVO');
END
GO
DECLARE @catId_258359 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'POSTRES Y HELADOS'));
IF @catId_258359 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258359' OR UPPER(nombre) = UPPER(N'SUNDAE MORA'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258359,
            descripcion = N'HELADO DE VAINILLA + TOPPING DE MORA',
            precio = 1.85,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258359',
            imagen_url = N'/images/products/258359-sundae-mora.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258359' OR UPPER(nombre) = UPPER(N'SUNDAE MORA');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258359, N'SUNDAE MORA', N'HELADO DE VAINILLA + TOPPING DE MORA', 1.85, 0, 1, N'258359', N'/images/products/258359-sundae-mora.webp', NULL, NULL);
END
GO
DECLARE @catId_258425 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PONTE PILAS'));
IF @catId_258425 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258425' OR UPPER(nombre) = UPPER(N'2 PAPAS GRANDES PYR'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258425,
            descripcion = N'2 PAPAS FRITAS GRANDES',
            precio = 3.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258425',
            imagen_url = N'/images/products/258425-2-papas-grandes-pyr.webp',
            es_combo = 0,
            disponible = 1
        WHERE codigo_externo = N'258425' OR UPPER(nombre) = UPPER(N'2 PAPAS GRANDES PYR');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258425, N'2 PAPAS GRANDES PYR', N'2 PAPAS FRITAS GRANDES', 3.99, 0, 1, N'258425', N'/images/products/258425-2-papas-grandes-pyr.webp', NULL, NULL);
END
GO
DECLARE @catId_258428 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'PONTE PILAS'));
IF @catId_258428 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258428' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE CRUNCH'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258428,
            descripcion = N'6 PRESAS + 2 RUSTER CON QUESO + 1 PAPA FRITA GRANDE + GASEOSA 1 LT',
            precio = 14.99,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258428',
            imagen_url = N'/images/products/258428-parte-y-comparte-crunch.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258428' OR UPPER(nombre) = UPPER(N'PARTE Y COMPARTE CRUNCH');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258428, N'PARTE Y COMPARTE CRUNCH', N'6 PRESAS + 2 RUSTER CON QUESO + 1 PAPA FRITA GRANDE + GASEOSA 1 LT', 14.99, 1, 1, N'258428', N'/images/products/258428-parte-y-comparte-crunch.webp', NULL, NULL);
END
GO
DECLARE @catId_258545 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CHICKY LUNCH'));
IF @catId_258545 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258545' OR UPPER(nombre) = UPPER(N'CHICKY LUNCH RUSTER'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258545,
            descripcion = N'1  RUSTER + 1 PAPA FRITA REG + 1 JUGO DELI + 1 KINDER JOY',
            precio = 5.50,
            precio_anterior = NULL,
            badge = N'AHORA A MENOR PRECIO',
            codigo_externo = N'258545',
            imagen_url = N'/images/products/258545-chicky-lunch-ruster.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258545' OR UPPER(nombre) = UPPER(N'CHICKY LUNCH RUSTER');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258545, N'CHICKY LUNCH RUSTER', N'1  RUSTER + 1 PAPA FRITA REG + 1 JUGO DELI + 1 KINDER JOY', 5.50, 1, 1, N'258545', N'/images/products/258545-chicky-lunch-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
END
GO
DECLARE @catId_258332 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CHICKY LUNCH'));
IF @catId_258332 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'258332' OR UPPER(nombre) = UPPER(N'CHICKY LUNCH'))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_258332,
            descripcion = N'1 PRESA + 1 PAPA FRITA REG + JUGO TRU + KINDER JOY',
            precio = 5.50,
            precio_anterior = NULL,
            badge = NULL,
            codigo_externo = N'258332',
            imagen_url = N'/images/products/258332-chicky-lunch.webp',
            es_combo = 1,
            disponible = 1
        WHERE codigo_externo = N'258332' OR UPPER(nombre) = UPPER(N'CHICKY LUNCH');
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_258332, N'CHICKY LUNCH', N'1 PRESA + 1 PAPA FRITA REG + JUGO TRU + KINDER JOY', 5.50, 1, 1, N'258332', N'/images/products/258332-chicky-lunch.webp', NULL, NULL);
END
GO
DECLARE @catSp_0 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CYBER MONDAY'));
IF @catSp_0 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-CYBER-1')
        UPDATE dbo.PRODUCTO SET precio = 18.40, precio_anterior = 22.99, imagen_url = N'/images/products/281246-festin-variedad.webp', badge = N'-20% OFF', disponible = 1 WHERE codigo_externo = N'KFC-CYBER-1';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_0, N'FESTIN VARIEDAD APP', N'7 PRESAS DE POLLO KFC + 6 ALITAS PICANTES + 1 POP CORN GRANDE + 1 PAPA FRITA GRANDE + 1 GASEOSA 1.5L', 18.40, 1, 1, N'KFC-CYBER-1', N'/images/products/281246-festin-variedad.webp', 22.99, N'-20% OFF');
END
GO
DECLARE @catSp_1 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CYBER MONDAY'));
IF @catSp_1 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-CYBER-2')
        UPDATE dbo.PRODUCTO SET precio = 11.60, precio_anterior = 14.50, imagen_url = N'/images/products/264657-parte-y-comparte-xl.webp', badge = N'-20% OFF', disponible = 1 WHERE codigo_externo = N'KFC-CYBER-2';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_1, N'PARTE Y COMPARTE ALITAS APP', N'4 PRESAS DE POLLO + 6 ALITAS PICANTES + 1 POP CORN + 2 PAPAS FRITAS + 2 BEBIDAS', 11.60, 1, 1, N'KFC-CYBER-2', N'/images/products/264657-parte-y-comparte-xl.webp', 14.50, N'-20% OFF');
END
GO
DECLARE @catSp_2 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'CUPONES APP'));
IF @catSp_2 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-CUPON-5P')
        UPDATE dbo.PRODUCTO SET precio = 9.50, precio_anterior = 13.50, imagen_url = N'/images/products/258279-parte-y-comparte-5-presas.webp', badge = N'CUPON APP', disponible = 1 WHERE codigo_externo = N'KFC-CUPON-5P';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_2, N'CUPON PARTE Y COMPARTE 5 PRESAS APP', N'5 PRESAS + 2 PAPAS FRITAS REGULARES + 2 BEBIDAS PERSONALES', 9.50, 1, 1, N'KFC-CUPON-5P', N'/images/products/258279-parte-y-comparte-5-presas.webp', 13.50, N'CUPON APP');
END
GO
DECLARE @catSp_3 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'EXTRAS Y AGRANDADOS'));
IF @catSp_3 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-EXT-22OZ')
        UPDATE dbo.PRODUCTO SET precio = 0.70, precio_anterior = NULL, imagen_url = N'/images/extras/sabor-de-bebida-pepsi-black.webp', badge = N'EXTRA', disponible = 1 WHERE codigo_externo = N'KFC-EXT-22OZ';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_3, N'AGRANDA A VASO 22 ONZ', N'AGRANDA TU BEBIDA A VASO DE 22 ONZAS', 0.70, 0, 1, N'KFC-EXT-22OZ', N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, N'EXTRA');
END
GO
DECLARE @catSp_4 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'EXTRAS Y AGRANDADOS'));
IF @catSp_4 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-EXT-MEGA')
        UPDATE dbo.PRODUCTO SET precio = 1.50, precio_anterior = NULL, imagen_url = N'/images/extras/mejora-tu-combo-mega-agrandado.webp', badge = N'EXTRA', disponible = 1 WHERE codigo_externo = N'KFC-EXT-MEGA';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_4, N'MEGA AGRANDADO', N'AGRANDA PAPA REG. A GDE. Y BEBIDA DE 12 OZ. A 22 OZ.', 1.50, 0, 1, N'KFC-EXT-MEGA', N'/images/extras/mejora-tu-combo-mega-agrandado.webp', NULL, N'EXTRA');
END
GO
DECLARE @catSp_5 INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER(N'EXTRAS Y AGRANDADOS'));
IF @catSp_5 IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = N'KFC-EXT-AROS')
        UPDATE dbo.PRODUCTO SET precio = 0.99, precio_anterior = NULL, imagen_url = N'/images/products/276964-aros-de-cebolla-x-5.webp', badge = N'EXTRA', disponible = 1 WHERE codigo_externo = N'KFC-EXT-AROS';
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_5, N'CAMBIO PAPAS X AROS DE CEBOLLA X5', N'CAMBIA TUS PAPAS REGULARES POR 5 AROS DE CEBOLLA', 0.99, 0, 1, N'KFC-EXT-AROS', N'/images/products/276964-aros-de-cebolla-x-5.webp', NULL, N'EXTRA');
END
GO

UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258341-big-box-recargado.webp' WHERE id_producto IN (1) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258249-combo-completo.webp' WHERE id_producto IN (2) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258250-combo-ideal.webp' WHERE id_producto IN (3) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258854-combo-twister.webp' WHERE id_producto IN (4) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258327-combo-burger-original.webp' WHERE id_producto IN (5,6) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/281246-festin-variedad.webp' WHERE id_producto IN (8,9,10) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258253-6-alitas-picantes.webp' WHERE id_producto IN (11,12,13) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-pop-corn-grande.webp' WHERE id_producto IN (14,15) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-papa-frita-grande.webp' WHERE id_producto IN (16,17) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-ensalada-de-col-gr.webp' WHERE id_producto IN (18) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/sabor-de-bebida-pepsi-black.webp' WHERE id_producto IN (21,22,23,25) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/sabor-de-bebida-cambio-vaso-cola-x-agua.webp' WHERE id_producto IN (24) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp' WHERE id_producto IN (26,27,28,29) AND imagen_url IS NULL;
GO
PRINT 'Catalogo completo KFC Ecuador sincronizado en SQL Server.';
GO
