USE UDEMY
GO
-- Consulta anidada
-- Obtener el o los 3 estudiantes
-- con las inscripcion mas antigua
SELECT DISTINCT TOP 3
    E.nombre
FROM inscripciones AS I
INNER JOIN estudiantes AS E
ON I.id_estudiante = E.id_estudiante
WHERE I.fecha_inscripcion = (
SELECT MIN(fecha_inscripcion)
FROM inscripciones)
-- Consulta Correlacionada
-- Aquella consulta con una subconsulta que depende
-- de cada resultaod d ela consulta principal
-- Regresar cursos con mas de 1 inscripcion
SELECT
    nombre
FROM cursos AS C
WHERE (SELECT COUNT(I.id_inscripcion)
       FROM inscripciones AS I
       WHERE I.id_curso=C.id_curso
       )>1
-- Mostrar los cursos con precio menor al promedio
SELECT
    *
FROM cursos
WHERE precio < (SELECT AVG(precio) FROM cursos)
-- mOSTRAR EL TOTAL GASTADO POR LOS ESTUDIANTES EN SUS PEDIDOS
WITH estudiante_costo AS(
SELECT
    I.id_estudiante,
    SUM(C.precio) AS TOTAL_GASTADO
FROM inscripciones AS I
INNER JOIN cursos as C
ON I.id_curso = C.id_curso
GROUP BY I.id_estudiante
)
SELECT
    E.nombre AS ESTUDIANTE,
    EC.TOTAL_GASTADO
FROM estudiante_costo AS EC
INNER JOIN estudiantes AS E
ON EC.id_estudiante=E.id_estudiante
