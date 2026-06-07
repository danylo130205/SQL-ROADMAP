USE BCP
-- Inserción de áreas
INSERT INTO areas(nombre, descripcion)
VALUES
('Recursos Humanos', 'Gestion del personal y contrataciones'),
('Sistemas', 'Desarrollo y soporte tecnologico'),
('Finanzas', 'Control financiero y presupuestos'),
('Marketing', 'Publicidad y estrategias comerciales'),
('Operaciones', 'Gestion de procesos internos');
GO
-- Inserción de empleados
INSERT INTO empleados(
    nombre,
    apellido,
    dni,
    correo,
    id_area
)
VALUES
('Juan', 'Perez', '12345678', 'juan.perez@bcp.com', 1),
('Maria', 'Gomez', '23456789', 'maria.gomez@bcp.com', 2),
('Carlos', 'Lopez', '34567890', 'carlos.lopez@bcp.com', 2),
('Ana', 'Torres', '45678901', 'ana.torres@bcp.com', 3),
('Luis', 'Ramirez', '56789012', 'luis.ramirez@bcp.com', 4),
('Sofia', 'Castro', '67890123', 'sofia.castro@bcp.com', 5),
('Pedro', 'Flores', '78901234', 'pedro.flores@bcp.com', 1),
('Valeria', 'Diaz', '89012345', 'valeria.diaz@bcp.com', 3);
GO

-- Consulta poco optimizada
SELECT *
FROM empleados
WHERE nombre LIKE '%Carlos%';
-- Cuando el patrón comienza con '%',
-- SQL Server normalmente no puede aprovechar
-- un índice y debe recorrer gran parte de la tabla.

-- Crear índice para búsquedas frecuentes por nombre
CREATE INDEX idx_empleado_nombre
ON empleados(nombre);

-- Consulta más eficiente
SELECT *
FROM empleados
WHERE nombre LIKE 'Carlos%';

-- Optimización de Consultas con Estadísticas e Índices
-- Activar estadísticas
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT *
FROM empleados
WHERE dni = '12345678';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
CREATE INDEX ix_empleados_dni ON empleados(dni);
GO
-- Actualiza las estadísticas que utiliza SQL Server
-- para generar planes de ejecución eficientes.
UPDATE STATISTICS empleados;
GO

--- OPTIMIZAR POR CAMPO FECHA
CREATE PARTITION FUNCTION pf_fecha_compra(DATETIME2)
AS RANGE RIGHT FOR VALUES
    (
    ('2020-01-01'),
    ('2021-01-01')
    );-- DEFINE puntos de corte, lo cual crea 3 secciones.
-- Cada valor define un límite de partición.
-- 2 límites generan 3 particiones:
-- < 2020
-- >= 2020 y < 2021
-- >= 2021
CREATE PARTITION SCHEME ps_fecha_compra
AS PARTITION pf_fecha_compra ALL TO ( [PRIMARY] ) -- Manda todas las
-- secciones al PRIMARY

CREATE TABLE obsParticiones
(
    idcompra INT,
    fecha_compra DATETIME2,
    costo INT

) ON ps_fecha_compra(fecha_compra) -- SE MANDA AL SCHEMA EL CAMPO A PARTICIONAR
-- LUEGO SE DEBE INGRESAR LOS REGISTROS EN LA TABLA PARTICIONADA
INSERT INTO obsParticiones
(idcompra, fecha_compra, costo)
VALUES
(1, '2019-05-15', 100),
(2, '2020-08-10', 200),
(3, '2021-03-25', 300);
-- CONSULTAR DE FORMA OPTIMIZADA MEDIANTE LAS PARTICIONES
SELECT *
FROM obsParticiones
WHERE fecha_compra >= '2020-01-01'
  AND fecha_compra < '2021-01-01'; -- buscará solo en la segunda particion (ENTRE 2020 Y 2021)

-- Ver las particiones que existen en la tabla obsParticiones
SELECT
    partition_id,
    rows
FROM sys.partitions
WHERE object_id = OBJECT_ID('obsParticiones');