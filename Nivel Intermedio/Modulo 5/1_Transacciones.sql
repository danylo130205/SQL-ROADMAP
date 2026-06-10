CREATE DATABASE BCP
GO
USE BCP
GO
CREATE TABLE cuentas (
    id_cuenta NCHAR(7),
    propietario NVARCHAR(150),
    saldo DECIMAL(18, 2) NOT NULL,
    fecha_creacion DATETIME2 DEFAULT GETDATE()
    CONSTRAINT pk_cuenta PRIMARY KEY (id_cuenta),
    CONSTRAINT ch_id CHECK (LEN(id_cuenta)=7),
    CONSTRAINT ch_saldo CHECK (saldo>=0)
);
GO
ALTER TABLE cuentas DROP CONSTRAINT ch_id;
GO
ALTER TABLE cuentas ADD CONSTRAINT ch_id CHECK (id_cuenta LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
GO
CREATE TABLE transacciones (
    id_transaccion INT IDENTITY(1,1),
    id_cuenta_origen NCHAR(7) NOT NULL ,
    id_cuenta_destino NCHAR(7) NOT NULL ,
    monto DECIMAL(18, 2) NOT NULL,
    fecha_transaccion DATETIME2 DEFAULT GETDATE(),
    estado VARCHAR(20) DEFAULT 'PENDIENTE' NOT NULL,
    CONSTRAINT
        pk_transaccion PRIMARY KEY (id_transaccion),
    CONSTRAINT
        fk_origen FOREIGN KEY (id_cuenta_origen)
            REFERENCES cuentas(id_cuenta)
            ON DELETE NO ACTION
            ON UPDATE NO ACTION ,
    CONSTRAINT
        fk_destino FOREIGN KEY (id_cuenta_destino)
            REFERENCES cuentas(id_cuenta)
            ON DELETE NO ACTION
            ON UPDATE NO ACTION ,
    CONSTRAINT
        ch_monto CHECK (monto>0),
    CONSTRAINT
        ch_estado CHECK (estado
                             IN ('PENDIENTE'
                             ,'APROBADO'
                             ,'CANCELADO')
            ),
    CONSTRAINT
        ch_origen_destino CHECK (id_cuenta_origen<>id_cuenta_destino)

);
GO
CREATE TABLE movimientos(
    id_movimiento INT IDENTITY(1,1),
    id_cuenta NCHAR(7) NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    monto DECIMAL(18,2) NOT NULL,
    fecha_movimiento DATETIME2 DEFAULT GETDATE(),

    CONSTRAINT pk_movimiento
        PRIMARY KEY(id_movimiento),

    CONSTRAINT fk_movimiento_cuenta
        FOREIGN KEY(id_cuenta)
        REFERENCES cuentas(id_cuenta)
);
GO
ALTER TABLE movimientos ADD CONSTRAINT ch_tipo CHECK (tipo IN ('RETIRO','DEPOSITO'))

-- Insertamos datos en la tabla Accounts
INSERT INTO cuentas(id_cuenta, propietario, saldo)
VALUES
('0000001', 'Juan Perez', 5000.00),
('0000002', 'Maria Lopez', 3200.00),
('0000003', 'Carlos Diaz', 1500.00),
('0000004', 'Ana Torres', 8000.00),
('0000005', 'Luis Ramos', 250.00),
('0000006', 'Sofia Vargas', 12000.00),
('0000007', 'Diego Castillo', 950.00),
('0000008', 'Valeria Flores', 4200.00),
('0000009', 'Miguel Rojas', 700.00),
('0000010', 'Fernanda Ruiz', 6000.00);
GO
DECLARE @monto DECIMAL(18,2);
DECLARE @origen NCHAR(7);
DECLARE @destino NCHAR(7);

SET @monto = 500.00;
SET @origen = '0000006';
SET @destino = '0000005';

SET TRANSACTION ISOLATION LEVEL READ COMMITTED
BEGIN TRANSACTION

    BEGIN TRY
        -- Verificamos que las cuentas sean diferentes
            IF @origen = @destino
    THROW 50003, 'La cuenta origen y destino no pueden ser iguales.', 1;
        -- Verificamos que existan las 2 cuentas
            IF NOT EXISTS(
            SELECT
                1
            FROM cuentas
            WHERE id_cuenta= @origen)
                THROW 50001, 'No existe la cuenta de origen',1;
            IF NOT EXISTS(
                SELECT
                    1
                FROM  cuentas
                WHERE id_cuenta = @destino
            )
                THROW 50002, 'No existe la ceuta de destino',1;
        -- Verificamos que la cuenta de origen tenga el saldo suficiente
            IF NOT EXISTS(
                SELECT
                    1
                FROM  cuentas WITH (UPDLOCK )
                WHERE id_cuenta = @origen AND saldo>= @monto
            )
                THROW 50000, 'Saldo insuficiente.', 1;

        -- Restamos de la cuenta origen
        UPDATE cuentas
        SET saldo = saldo - @monto
        WHERE id_cuenta = @origen;

        -- Sumamos a la cuenta destino
        UPDATE cuentas
        SET saldo = saldo + @monto
        WHERE id_cuenta = @destino;

        --Guardamos la transaccion
        INSERT INTO transacciones
            (id_cuenta_origen, id_cuenta_destino, monto,estado)
        VALUES
            (@origen,
             @destino,
             @monto,
             'APROBADO')

        INSERT INTO movimientos  (id_cuenta, tipo, monto)
            VALUES (@origen,'RETIRO',@monto);

        INSERT INTO movimientos  (id_cuenta, tipo, monto)
            VALUES (@destino,'DEPOSITO',@monto);

        COMMIT TRANSACTION;
        PRINT 'Transferencia realizada con éxito';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS ErrorMensaje;
    END CATCH;
SELECT
    *
FROM cuentas
/*
PROPIEDADES ACID EMPLEADAS.
1: ATOMICIDAD: La transacció se ejcuta completamente, es todo o nada
Si alguna parte de la transacción genera error, entonces se cancela todo
y se regresa a como estaba antes
2: Consistencia: La transacción mantiene la BD en un estado válido,
respetando todas las restricciones (PK, FK, CHECK, NOT NULL, etc.).
3:Aislamiento:
Niveles de Aislamiento
 - Read Uncommitted . Permite LEER datos no confirmados.
 - Read Comitted .-Solo Permite LEER datos confirmados.
 - REPEATABLE READ.- Evita que los registros leídos sean
modificados por otras transacciones hasta finalizar la
transacción actual.
 - SERIALIZABLE.- Máximo nivel de aislamiento basado en bloqueos.
Evita Dirty Reads, Non-Repeatable Reads y Phantom Reads.

En este caso se utilizó READ COMMITTED para trabajar únicamente con
datos confirmados. Además, se empleó UPDLOCK para reservar la fila
de la cuenta origen durante la validación y actualización del saldo,
evitando que otras transacciones la modifiquen simultáneamente.

4: Durabilidad: Los datos guardados luego del COMMIT
son permanentes incluso su falla el sistema


SERIALIZABLE = protección máxima mediante bloqueos.

UPDLOCK = reservar una fila que será actualizada.

UPDATE = ya genera bloqueos exclusivos automáticamente.
*/
