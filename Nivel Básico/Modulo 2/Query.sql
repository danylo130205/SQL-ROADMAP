-- Conociendo el entorno de trabajo:

-- 1: Conocer las bases de datos existentes
/*
SELECT name FROM sys.databases;
Nos regresa las siguientes bases de datos:
master
tempdb
model
msdb
*/
-- 2: Crear una bd utilizando comandos básicos;
CREATE DATABASE UDEMY
/*
SELECT name FROM sys.databases;
Nos regresa las siguientes bases de datos:
master
tempdb
model
msdb
UDEMY
*/
GO
-- 3: Ubicarnos dentro de la bd UDEMY.
USE UDEMY
GO
-- 4: Crear las tablas que utilizaremos
CREATE TABLE estudiantes
(
    id_estudiante INT IDENTITY(1,1),
    nombre NVARCHAR(100) DEFAULT 'USUARIO',
    correo NVARCHAR(200) NOT NULL ,
    telefono CHAR(9),
    fecha_registro DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_estudiante PRIMARY KEY  (id_estudiante),
    CONSTRAINT ch_telefono CHECK (LEN(telefono)=9),
    CONSTRAINT uq_correo UNIQUE (correo)
)
GO
CREATE TABLE categorias
(
    id_categoria INT IDENTITY(1,1),
    nombre NVARCHAR(200) NOT NULL,
    descripcion NVARCHAR(MAX) NULL,
    CONSTRAINT pk_categoria PRIMARY KEY (id_categoria)
)
GO
CREATE TABLE cursos
(
    id_curso INT IDENTITY(1,1),
    nombre NVARCHAR(200) NOT NULL ,
    descripcion NVARCHAR(MAX) NULL,
    precio DECIMAL(10,2) NOT NULL,
    id_categoria INT NOT NULL,
    nivel NVARCHAR(100) DEFAULT 'BASICO',
    CONSTRAINT pk_curso PRIMARY KEY (id_curso),
    CONSTRAINT fk_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria),
    CONSTRAINT ch_precio CHECK (precio>0),
    CONSTRAINT ch_nivel CHECK (nivel in('BASICO','MEDIO','AVANZADO'))

)
GO
CREATE TABLE inscripciones
(
    id_inscripcion INT IDENTITY(1,1),
    id_estudiante INT NOT NULL,
    id_curso INT NOT NULL,
    fecha_inscripcion DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT pk_inscripcion PRIMARY KEY (id_inscripcion),
    CONSTRAINT fk_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id_estudiante),
    CONSTRAINT  fk_curso FOREIGN KEY (id_curso) REFERENCES cursos(id_curso)
)
GO
-- 5: Verificamos que se crearon las tablas
SELECT name FROM sys.tables;
/* Nos regresa:
estudiantes
categorias
cursos
inscripciones
*/
-- 6: Verificamos los campos de las tablas creadas
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'estudiantes';
/* Nos regresa
COLUMN_NAME,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,IS_NULLABLE
id_estudiante,int,,NO
nombre,nvarchar,100,YES
correo,nvarchar,200,NO
telefono,char,9,YES
fecha_registro,datetime2,,NO
*/
INSERT INTO categorias (nombre, descripcion)
VALUES
('Data Science', 'Cursos de ciencia de datos'),
('Programacion', 'Cursos de desarrollo de software'),
('Bases de Datos', 'NO SE - Cursos de SQL y modelado'),
('Cloud Computing', 'Cursos de servicios en la nube'),
('Business Intelligence', '');
GO
INSERT INTO estudiantes (nombre, correo, telefono)
VALUES
('Juan Perez', 'juan@gmail.com', '987654321'),
('Maria Lopez', 'maria@gmail.com', '912345678'),
('Carlos Torres', 'carlos@gmail.com', '923456789'),
('Ana Ruiz', 'ana@gmail.com', '934567891'),
('Luis Gomez', 'luis@gmail.com', '945678912');
GO
INSERT INTO cursos(nombre,descripcion,precio,id_categoria,nivel)
VALUES
('Python para Analisis de Datos','Python orientado a analisis',
    99.90,1,'BASICO'),
(
    'SQL Server desde Cero','Consultas SQL fundamentales',
    79.90,3,'BASICO'),
(
    'Power BI Profesional','Dashboards e indicadores',
    119.90,5,'MEDIO'),
(
    'AWS Fundamentals','Introduccion a AWS',
    149.90,4,'BASICO'),
(
    'Java Spring Boot','Desarrollo backend',
    129.90,2,'AVANZADO');
GO
INSERT INTO inscripciones(id_estudiante,id_curso)
VALUES
(1,1),
(1,2),
(2,1),
(2,3),
(3,2),
(3,4),
(4,5),
(5,1),
(5,3),
(5,4);
GO
SELECT * FROM categorias
GO
UPDATE categorias SET descripcion='Cursos de SQL y modelado' WHERE id_categoria=3
GO
UPDATE categorias SET descripcion='Cursos de analisis y visualizacion' WHERE id_categoria=5
GO
-- Se detecta que la tabla permite registrar correos inválidos y nombres demasiado cortos.

INSERT INTO estudiantes (nombre, correo, telefono) VALUES ('A','AS','785496275')
GO
SELECT * FROM estudiantes
GO
-- Eliminamos el registro de prueba que incumple las reglas de negocio
DELETE FROM estudiantes WHERE id_estudiante = 6
GO
-- Agregamos nuevas restricciones para mejorar
-- la calidad de los datos.
ALTER TABLE estudiantes ADD CONSTRAINT ch_correo CHECK (correo like '%@gmail.com')
GO
ALTER TABLE estudiantes ADD CONSTRAINT ch_nombre CHECK (LEN(nombre)>=4)
GO
-- Al intentar ingresar nuevamente el registro erróneo,
-- la operación fallará debido a las restricciones creadas.
-- Insertamos un registro válido para verificar el correcto funcionamiento.
INSERT INTO estudiantes (nombre, correo, telefono) VALUES ('ANDY','AS@gmail.com','785496275')
GO

