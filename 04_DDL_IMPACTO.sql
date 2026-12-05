CREATE TABLE categoria (
    id_categoria INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    nombre  VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE marca (
    id_marca INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    nombre  VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE usuario (
    id_usuario INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    nombre      VARCHAR(80) NOT NULL,
    usuario     VARCHAR(30) NOT NULL UNIQUE,
    contrasena  VARCHAR(255) NOT NULL,
    rol         VARCHAR(10) NOT NULL
            CHECK (rol IN ('dueña', 'vendedora'))
);

CREATE TABLE prenda (
    id_prenda INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_categoria  INTEGER NOT NULL REFERENCES categoria (id_categoria),
    id_marca      INTEGER NOT NULL REFERENCES marca (id_marca),
    talla         VARCHAR(10) NOT NULL DEFAULT 'Única',
    color         VARCHAR(30) NOT NULL,
    corte         VARCHAR(12)
            CHECK (corte IN ('Slim Fit', 'Regular Fit', 'Skinny')),
    manga         VARCHAR(3)
            CHECK (manga IN ('M/L', 'M/C')),
    cuello        VARCHAR(3)
            CHECK (cuello IN ('C/C', 'S/C')),
    precio        NUMERIC(10,2) NOT NULL
            CHECK (precio > 0),
    stock         INTEGER NOT NULL DEFAULT 0
            CHECK (stock >= 0),
    stock_defectuoso INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT manga_o_cuello CHECK (
         manga IS NULL OR cuello IS NULL
    ),
    CONSTRAINT defectuosas_no_pasan_stock CHECK (
         stock_defectuoso >= 0 AND stock_defectuoso <= stock
    ),
    CONSTRAINT prenda_no_repetida UNIQUE NULLS NOT DISTINCT (
         id_categoria, id_marca, talla, color, corte, manga, cuello
    )
);

CREATE TABLE oferta (
    id_oferta INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    motivo          VARCHAR(100) NOT NULL,
    tipo_descuento  VARCHAR(10) NOT NULL
            CHECK (tipo_descuento IN ('porcentaje', 'Bs')),
    valor           NUMERIC(10,2) NOT NULL
            CHECK (valor > 0),
    fecha_inicio    DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_quitada   DATE,
    id_usuario      INTEGER NOT NULL REFERENCES usuario (id_usuario),

    CONSTRAINT porcentaje_hasta_100 CHECK (
         tipo_descuento != 'porcentaje' OR valor <= 100
    ),
    CONSTRAINT fechas_oferta CHECK (
         fecha_quitada IS NULL OR fecha_quitada >= fecha_inicio
    )
);

CREATE TABLE oferta_prenda (
    id_oferta  INTEGER NOT NULL REFERENCES oferta (id_oferta) ON DELETE CASCADE,
    id_prenda  INTEGER NOT NULL REFERENCES prenda (id_prenda) ON DELETE CASCADE,
    PRIMARY KEY (id_oferta, id_prenda)
);

CREATE TABLE venta (
    id_venta INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    fecha_hora      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    rebaja_regateo  NUMERIC(10,2) NOT NULL DEFAULT 0
            CHECK (rebaja_regateo >= 0),
    motivo_regateo  VARCHAR(150),
    id_usuario      INTEGER NOT NULL REFERENCES usuario (id_usuario)
);

CREATE TABLE detalle_venta (
    id_detalle_venta INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_venta           INTEGER NOT NULL REFERENCES venta (id_venta) ON DELETE CASCADE,
    id_prenda          INTEGER NOT NULL REFERENCES prenda (id_prenda),
    cantidad           INTEGER NOT NULL
            CHECK (cantidad > 0),
    precio_unitario    NUMERIC(10,2) NOT NULL
            CHECK (precio_unitario > 0),
    descuento_oferta   NUMERIC(10,2) NOT NULL DEFAULT 0
            CHECK (descuento_oferta >= 0),
    descuento_defecto  NUMERIC(10,2) NOT NULL DEFAULT 0
            CHECK (descuento_defecto >= 0),
    motivo_descuento   VARCHAR(150),

    CONSTRAINT descuento_no_pasa_precio CHECK (
         descuento_oferta + descuento_defecto <= precio_unitario * cantidad
    ),
    CONSTRAINT defecto_con_motivo CHECK (
         (descuento_defecto = 0) OR
         (descuento_defecto > 0 AND motivo_descuento IS NOT NULL)
    )
);

CREATE TABLE devolucion (
    id_devolucion INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_venta           INTEGER NOT NULL REFERENCES venta (id_venta),
    id_prenda          INTEGER NOT NULL REFERENCES prenda (id_prenda),
    fecha_hora         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cantidad           INTEGER NOT NULL
            CHECK (cantidad > 0),
    monto_reembolsado  NUMERIC(10,2) NOT NULL DEFAULT 0
            CHECK (monto_reembolsado >= 0),
    motivo             VARCHAR(150) NOT NULL,
    con_defecto        BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE proveedor (
    id_proveedor INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    nombres           VARCHAR(60) NOT NULL,
    apellido_paterno  VARCHAR(40) NOT NULL,
    apellido_materno  VARCHAR(40),
    calle             VARCHAR(80),
    numero            VARCHAR(10),
    zona              VARCHAR(60),
    ciudad            VARCHAR(40) NOT NULL
);

CREATE TABLE proveedor_telefono (
    id_proveedor  INTEGER NOT NULL REFERENCES proveedor (id_proveedor) ON DELETE CASCADE,
    telefono      VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_proveedor, telefono)
);

CREATE TABLE proveedor_categoria (
    id_proveedor  INTEGER NOT NULL REFERENCES proveedor (id_proveedor) ON DELETE CASCADE,
    id_categoria  INTEGER NOT NULL REFERENCES categoria (id_categoria),
    PRIMARY KEY (id_proveedor, id_categoria)
);

CREATE TABLE compra (
    id_compra INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_proveedor         INTEGER NOT NULL REFERENCES proveedor (id_proveedor),
    fecha                DATE NOT NULL DEFAULT CURRENT_DATE,
    tipo_pago            VARCHAR(7) NOT NULL
            CHECK (tipo_pago IN ('contado', 'credito')),
    fecha_pago_acordada  DATE,
    total                NUMERIC(10,2) NOT NULL
            CHECK (total > 0),

    CONSTRAINT fecha_acordada_solo_credito CHECK (
         (tipo_pago = 'credito') OR
         (tipo_pago = 'contado' AND fecha_pago_acordada IS NULL)
    )
);

CREATE TABLE detalle_compra (
    id_detalle_compra INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_compra       INTEGER NOT NULL REFERENCES compra (id_compra) ON DELETE CASCADE,
    id_prenda       INTEGER NOT NULL REFERENCES prenda (id_prenda),
    cantidad        INTEGER NOT NULL
            CHECK (cantidad > 0),
    costo_unitario  NUMERIC(10,2) NOT NULL
            CHECK (costo_unitario > 0),

    CONSTRAINT prenda_una_vez_por_compra UNIQUE (id_compra, id_prenda)
);

CREATE TABLE movimiento_caja (
    id_movimiento INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    fecha_hora     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo           VARCHAR(15) NOT NULL
            CHECK (tipo IN ('pago_venta', 'reembolso', 'pago_proveedor', 'gasto', 'retiro')),
    metodo         VARCHAR(8) NOT NULL
            CHECK (metodo IN ('efectivo', 'QR')),
    monto          NUMERIC(10,2) NOT NULL
            CHECK (monto > 0),
    concepto       VARCHAR(150),
    id_usuario     INTEGER NOT NULL REFERENCES usuario (id_usuario),
    id_venta       INTEGER REFERENCES venta (id_venta),
    id_devolucion  INTEGER REFERENCES devolucion (id_devolucion),
    id_compra      INTEGER REFERENCES compra (id_compra),

    CONSTRAINT movimiento_segun_tipo CHECK (
         (tipo = 'pago_venta'     AND id_venta IS NOT NULL) OR
         (tipo = 'reembolso'      AND id_devolucion IS NOT NULL) OR
         (tipo = 'pago_proveedor' AND id_compra IS NOT NULL) OR
         (tipo IN ('gasto', 'retiro') AND concepto IS NOT NULL)
    ),
    CONSTRAINT retiro_solo_efectivo CHECK (
         (tipo != 'retiro') OR
         (tipo = 'retiro' AND metodo = 'efectivo')
    )
);

CREATE TABLE inventario (
    id_inventario INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    fecha_inicio      DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_fin         DATE,
    es_carga_inicial  BOOLEAN NOT NULL DEFAULT FALSE,
    efectivo_contado  NUMERIC(10,2)
            CHECK (efectivo_contado >= 0),
    qr_segun_zas      NUMERIC(10,2)
            CHECK (qr_segun_zas >= 0),
    id_usuario        INTEGER NOT NULL REFERENCES usuario (id_usuario),

    CONSTRAINT fechas_inventario CHECK (
         fecha_fin IS NULL OR fecha_fin >= fecha_inicio
    )
);

CREATE TABLE detalle_inventario (
    id_detalle_inventario INTEGER GENERATED ALWAYS AS IDENTITY
            PRIMARY KEY,
    id_inventario     INTEGER NOT NULL REFERENCES inventario (id_inventario) ON DELETE CASCADE,
    id_prenda         INTEGER NOT NULL REFERENCES prenda (id_prenda),
    cantidad_sistema  INTEGER NOT NULL
            CHECK (cantidad_sistema >= 0),
    cantidad_contada  INTEGER NOT NULL
            CHECK (cantidad_contada >= 0),
    costo_unitario    NUMERIC(10,2) NOT NULL
            CHECK (costo_unitario >= 0),
    costo_estimado    BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT prenda_una_vez_por_inventario UNIQUE (id_inventario, id_prenda)
);
