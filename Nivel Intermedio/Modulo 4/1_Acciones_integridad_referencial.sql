CREATE DATABASE BCP
GO
USE BCP
GO
------------------------------
CREATE TABLE areas(
    id_area INT IDENTITY(1,1),
    nombre NVARCHAR(150) NOT NULL,
    descripcion NVARCHAR(MAX)
    CONSTRAINT pk_area PRIMARY KEY (id_area),
    CONSTRAINT uq_nombre UNIQUE (nombre)
)
GO
CREATE TABLE empleados(
    id_empleado INT IDENTITY(1,1),
    nombre NVARCHAR(150),
    apellido NVARCHAR(150),
    dni NCHAR(8) NOT NULL,
    correo NVARCHAR(150) NOT NULL,
    id_area INT NOT NULL,
    CONSTRAINT pk_empleado PRIMARY KEY (id_empleado),
    CONSTRAINT uq_dni UNIQUE (dni),
    CONSTRAINT uq_correo UNIQUE (correo),
    CONSTRAINT fk_area FOREIGN KEY (id_area)
        REFERENCES areas(id_area)
        ON DELETE NO ACTION
)
GO
-- Acciones de integridad referencial:
-- NO ACTION (valor predeterminado):
-- Impide eliminar o actualizar un registro padre
-- cuando existen registros relacionados en la tabla hija.
--
-- CASCADE:
-- La eliminación o actualización realizada en la tabla
-- padre se propaga automáticamente a la tabla hija.
--
-- SET NULL:
-- Establece en NULL la clave foránea de los registros
-- hijos cuando el registro padre es eliminado o actualizado.
-- La columna debe permitir valores NULL.
--
-- En la práctica, la acción utilizada depende de las
-- reglas de negocio de cada sistema.
--
-- En este ejemplo se utiliza NO ACTION para evitar que
-- se elimine un área que todavía tiene empleados asociados,
-- preservando así la integridad de la información.
--
-- Si se utilizara ON DELETE CASCADE, al eliminar un área
-- también se eliminarían automáticamente todos los empleados
-- relacionados con ella.
--
-- Si se utilizara ON DELETE SET NULL, las claves foráneas
-- de los registros relacionados se establecerían
-- automáticamente en NULL.
-- La columna debe permitir valores NULL.
--
-- Si se utilizara ON DELETE SET DEFAULT, las claves foráneas
-- de los registros relacionados se reemplazarían por el valor
-- predeterminado definido para la columna.
--
-- Por ejemplo, si id_area tuviera DEFAULT 1 y el área eliminada
-- fuera referenciada por empleados, estos pasarían automáticamente
-- al área con id_area = 1.
-- Nota:
-- SET DEFAULT requiere que la columna tenga una restricción
-- DEFAULT. En este ejemplo id_area no posee un valor DEFAULT,
-- por lo que esta acción no podría utilizarse sin modificar
-- previamente la definición de la columna.