USE UDEMY
-- Contamos cuantos cursos hay por categoria
-- Mostramos el nomrbe de la categoría
GO
SELECT
    CA.nombre,
    COUNT(*) AS Total_Cursos_Categoria
FROM cursos as C
INNER JOIN categorias AS CA
ON C.id_categoria=CA.id_categoria
GROUP BY C.id_categoria, CA.nombre
ORDER BY Total_Cursos_Categoria
GO
-- Mostramos las inscripciones
-- detallando el nombre del alumno y curso
SELECT
    E.nombre AS ESTUDIANTE,
    C.nombre AS CURSO
FROM inscripciones AS I
INNER JOIN estudiantes as E
ON I.id_estudiante = E.id_estudiante
INNER JOIN cursos as C
ON I.id_curso=C.id_curso
-- Mostramos los cursos con el id de inscripcion
-- para ver si alguno no cuenta cn inscripcion
SELECT
    C.nombre as CURSO,
    I.id_inscripcion AS INSCRIPCION
FROM cursos AS C
LEFT JOIN inscripciones AS I
ON C.id_curso=I.id_curso
