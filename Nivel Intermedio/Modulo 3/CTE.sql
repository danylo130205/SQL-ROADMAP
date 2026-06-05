USE UDEMY
GO
/*
CTE
-Es Una Tabla "Virtual" definida con WITH al inicio de la consulta
-Divide consultas complejas en pasos logicos
-Evitar Subconsultas Repetidas
-Realizar consultas recursivas como jerarquias
*/
--Obtener el curso con mayor cantidad de inscripciones.
WITH cursos_inscripcion AS(
    SELECT
        E.nombre,
        COUNT(I.id_inscripcion) AS TOTAL_INSCRIPCIONES
    FROM inscripciones AS I
    INNER JOIN cursos AS E
    ON I.id_curso=E.id_curso
    GROUP BY E.id_curso, E.nombre
) SELECT
      nombre,
      TOTAL_INSCRIPCIONES
  FROM cursos_inscripcion
  WHERE TOTAL_INSCRIPCIONES = (
  select max(TOTAL_INSCRIPCIONES)
  FROM cursos_inscripcion)
GO
-- Calcular cuánto ha gastado cada estudiante en cursos.
-- Luego mostrar el promedio gastado por todos los estudiantes.
WITH gasto_cursos AS(
    SELECT
        E.nombre AS ESTUDIANTE,
        SUM(C.precio) AS GASTADO
    FROM inscripciones AS I
    INNER JOIN estudiantes AS E
    ON I.id_estudiante=E.id_estudiante
    INNER JOIN cursos AS C
    ON I.id_curso=C.id_curso
    GROUP BY E.id_estudiante, E.nombre
)
SELECT
    ESTUDIANTE,
    GASTADO,
    AVG(GASTADO) OVER (  ) AS GASTO_PROMEDIO
FROM gasto_cursos
