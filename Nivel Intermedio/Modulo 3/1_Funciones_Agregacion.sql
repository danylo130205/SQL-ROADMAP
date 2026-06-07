USE UDEMY
GO
/*
SELECT name from sys.tables
estudiantes
categorias
cursos
inscripciones
 */
-- Las funciones de agregación más usadas son SUM(),COUNT(),MAX(),MIN()

-- SUM(): Sumas los valores de un campo
/*
INSERT INTO cursos(nombre,descripcion,precio,id_categoria,nivel)
VALUES

('Python Avanzado','Programacion avanzada con Python',139.90,1,'AVANZADO'),
('Machine Learning con Python','Modelos predictivos y analisis',189.90,1,'AVANZADO'),
('Analisis de Datos con Pandas','Manipulacion y limpieza de datos',109.90,1,'MEDIO'),
('Desarrollo Web con Django','Aplicaciones web con Django',159.90,2,'MEDIO'),
('API REST con FastAPI','Creacion de APIs modernas',149.90,2,'MEDIO'),

('Java Fundamentos','Programacion orientada a objetos',89.90,2,'BASICO'),
('Java Avanzado','Colecciones, streams y concurrencia',169.90,2,'AVANZADO'),
('SQL Server Avanzado','Procedimientos almacenados y optimizacion',139.90,3,'AVANZADO'),
('Administracion de Bases de Datos','Gestion y mantenimiento de BD',179.90,3,'MEDIO'),
('PostgreSQL para Desarrolladores','Consultas y administracion',119.90,3,'MEDIO'),

('Azure Fundamentals','Conceptos basicos de la nube',149.90,4,'BASICO'),
('Docker y Contenedores','Despliegue con Docker',129.90,4,'MEDIO'),
('Kubernetes Essentials','Orquestacion de contenedores',199.90,4,'AVANZADO'),
('Power BI Avanzado','Modelado de datos y DAX',179.90,5,'AVANZADO'),
('Excel para Analisis de Datos','Funciones, tablas y reportes',69.90,5,'BASICO');
*/
-- Contamos cuantos cursos existen
SELECT
    COUNT(*) AS TOTAL_CURSOS
FROM cursos
-- Contamos cuantos cursos hay por categoria
SELECT
    id_categoria,
    COUNT(*) AS Total_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
ORDER BY Total_Cursos_Categoria DESC
-- Determinanmos el costo total de los cursos por categoria
SELECT
    id_categoria,
    SUM(precio) AS Precio_Total_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
ORDER BY Precio_Total_Cursos_Categoria DESC
-- Determinamos el costo promedio de cusos por categoría
SELECT
    id_categoria,
    AVG(precio) AS Precio_Promedio_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
ORDER BY Precio_Promedio_Cursos_Categoria DESC
-- Buscamos el precio mas caro de un curso por categoría
SELECT
    id_categoria,
    MAX(precio) AS Precio_MAX_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
ORDER BY Precio_MAX_Cursos_Categoria DESC
-- Buscamos el precio MINIMO de los cursos por categoría
SELECT
    id_categoria,
    MIN(precio) AS Precio_MIN_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
ORDER BY Precio_MIN_Cursos_Categoria DESC
-- Mosramos las categorias con mas de 3 cursos
SELECT
    id_categoria,
    COUNT(*) AS Total_Cursos_Categoria
FROM cursos
GROUP BY id_categoria
HAVING COUNT(*)>3
ORDER BY Total_Cursos_Categoria DESC
-- Consulta anidada
-- Mostramos el promedio de costo de todos los cursos de cada categoría
-- Lo filtramos para quedarnos solo con aquellos con promedio mayor al promedio general
SELECT
    id_categoria,
    AVG(precio) AS PRECIO_PROMEDIO_CURSOS
FROM cursos
GROUP BY id_categoria
HAVING AVG(precio) > (SELECT AVG(precio) FROM cursos)
ORDER BY  PRECIO_PROMEDIO_CURSOS
