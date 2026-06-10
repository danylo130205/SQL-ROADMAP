USE UDEMY;
-- vamos a insertar varias inscripciones
/*
estudiantes
categorias
cursos
inscripciones
*/
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'inscripciones';
GO

CREATE TYPE detalle_inscripciones2 AS TABLE
(
    id_estudiante INT,
    id_curso INT
);
GO
CREATE PROCEDURE inscribiendo2
    @detalle_inscripcion detalle_inscripciones2 READONLY
AS
BEGIN
    BEGIN TRANSACTION
        BEGIN TRY
            INSERT INTO inscripciones
                (id_estudiante,
                 id_curso)
                SELECT
                    id_estudiante,
                    id_curso
                FROM @detalle_inscripcion
        COMMIT TRANSACTION ;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION ;
            SELECT ERROR_MESSAGE() AS ErrorMensaje;
        END CATCH
END;

DECLARE @Lista_inscripcion2 detalle_inscripciones2;

INSERT INTO @Lista_inscripcion2
VALUES
    (5,2),
    (2,5),
    (3,1);

EXEC inscribiendo2 @Lista_inscripcion2;

SELECT * FROM inscripciones


