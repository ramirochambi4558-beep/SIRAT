-- =============================================
-- BASE DE DATOS: Menores desaparecidos
-- SQL Server
-- =============================================

CREATE DATABASE Desaparecidos
GO

USE Desaparecidos
GO

-- ---------------------------------------------
-- 1. Tablas sin llaves foraneas (se crean primero)
-- ---------------------------------------------

CREATE TABLE ROL (
    ID_Rol        INT PRIMARY KEY,
    Investigador  VARCHAR(50),
    Administrador VARCHAR(50)
)

CREATE TABLE ESTADO_CASO (
    ID_Estado        INT PRIMARY KEY,
    En_Investigacion VARCHAR(50),
    E_Abierto        VARCHAR(50),
    E_Cerrado        VARCHAR(50),
    E_Resuelto       VARCHAR(50)
)

CREATE TABLE DENUNCIANTE (
    ID_Denunciante   INT PRIMARY KEY,
    Nombre           VARCHAR(50),
    Apellido_P       VARCHAR(50),
    Apellido_M       VARCHAR(50),
    CI               INT,
    Telefono         INT,
    Telefono_Alterno INT,
    Vinculo          VARCHAR(50),
    Direccion        VARCHAR(200)
)

CREATE TABLE DISCAPACIDAD (
    ID_Discapacidad     INT PRIMARY KEY,
    Nombre_Discapacidad VARCHAR(50),
    Tipo                VARCHAR(50),
    Descripcion         VARCHAR(200)
)

-- ---------------------------------------------
-- 2. Tablas que dependen de las anteriores
-- ---------------------------------------------

CREATE TABLE PERSONAL (
    ID_Personal INT PRIMARY KEY,
    Nombre      VARCHAR(50),
    Apellido_P  VARCHAR(50),
    Apellido_M  VARCHAR(50),
    CI          INT,
    ID_Rol      INT,
    Telefono    VARCHAR(20),
    Correo      VARCHAR(100),
    Estado      VARCHAR(20),
    FOREIGN KEY (ID_Rol) REFERENCES ROL(ID_Rol)
)

CREATE TABLE USUARIO (
    ID_Usuario  INT PRIMARY KEY,
    ID_Personal INT,
    Usuario     VARCHAR(50),
    Contrasena  VARCHAR(50),
    Estado      VARCHAR(20),
    FOREIGN KEY (ID_Personal) REFERENCES PERSONAL(ID_Personal)
)

-- Departamento y Prioridad: los usa el formulario de casos y el reporte
-- estadistico (para filtrar por departamento)
CREATE TABLE CASO (
    ID_Caso      INT PRIMARY KEY,
    Nro_Caso     VARCHAR(20),
    Relato       TEXT,
    Fecha_Caso   DATE,
    Hora_D       TIME,
    Lugar_D      VARCHAR(100),
    ID_Estado    INT,
    Departamento VARCHAR(50),
    Prioridad    VARCHAR(20),
    FOREIGN KEY (ID_Estado) REFERENCES ESTADO_CASO(ID_Estado)
)

CREATE TABLE ENCARGADO (
    ID_Personal INT,
    ID_Caso     INT,
    PRIMARY KEY (ID_Personal, ID_Caso),
    FOREIGN KEY (ID_Personal) REFERENCES PERSONAL(ID_Personal),
    FOREIGN KEY (ID_Caso) REFERENCES CASO(ID_Caso)
)

CREATE TABLE REPORTA (
    ID_Denunciante   INT,
    ID_Caso          INT,
    Hora             TIME,
    Lugar            VARCHAR(100),
    Fecha_de_Reporte DATE,
    PRIMARY KEY (ID_Denunciante, ID_Caso),
    FOREIGN KEY (ID_Denunciante) REFERENCES DENUNCIANTE(ID_Denunciante),
    FOREIGN KEY (ID_Caso) REFERENCES CASO(ID_Caso)
)

CREATE TABLE M_DESAPARECIDO (
    ID_Menor             INT PRIMARY KEY,
    Nombres              VARCHAR(50),
    Apellido_P           VARCHAR(50),
    Apellido_M           VARCHAR(50),
    CI                   INT,
    Fecha_Nacimiento     DATE,
    Genero               VARCHAR(20),
    Nacionalidad         VARCHAR(50),
    Estatura             DECIMAL(4,2),
    Descripcion          TEXT,
    Senas_particulares   VARCHAR(200),
    Fotografia           VARCHAR(200),
    Fecha_Desaparicion   DATE,
    ID_Caso              INT,
    FOREIGN KEY (ID_Caso) REFERENCES CASO(ID_Caso)
)

CREATE TABLE DETALLE_DISCAPACIDAD (
    ID_Detalle      INT PRIMARY KEY,
    ID_Menor        INT,
    ID_Discapacidad INT,
    FOREIGN KEY (ID_Menor) REFERENCES M_DESAPARECIDO(ID_Menor),
    FOREIGN KEY (ID_Discapacidad) REFERENCES DISCAPACIDAD(ID_Discapacidad)
)

-- Condicion del menor cuando el caso se resuelve (con vida / sin vida).
-- La usa el reporte estadistico. Si se borra el caso, se borra tambien su fila.
CREATE TABLE CASO_LOCALIZACION (
    ID_Caso            INT PRIMARY KEY,
    Condicion          VARCHAR(20) NOT NULL CHECK (Condicion IN ('Con vida', 'Sin vida')),
    Fecha_Localizacion DATE,
    FOREIGN KEY (ID_Caso) REFERENCES CASO(ID_Caso) ON DELETE CASCADE
)
GO

-- ---------------------------------------------
-- 3. Datos de prueba
-- ---------------------------------------------

INSERT INTO ROL VALUES (1, 'Si', 'No')
INSERT INTO ROL VALUES (2, 'No', 'Si')

-- Estados del sistema (En_Investigacion, E_Abierto, E_Cerrado, E_Resuelto)
INSERT INTO ESTADO_CASO VALUES (1, 'Si', 'Si', 'No', 'No')   -- En investigacion
INSERT INTO ESTADO_CASO VALUES (2, 'No', 'No', 'Si', 'Si')   -- Resuelto
INSERT INTO ESTADO_CASO VALUES (3, 'No', 'Si', 'No', 'No')   -- Activo
INSERT INTO ESTADO_CASO VALUES (4, 'No', 'No', 'Si', 'No')   -- Cerrado

INSERT INTO PERSONAL VALUES (1, 'Carlos', 'Mamani', 'Quispe', 4567890, 1, '76543210', 'cmamani@sirat.bo', 'Activo')
INSERT INTO PERSONAL VALUES (2, 'Maria', 'Flores', 'Choque', 5678901, 2, '77654321', 'mflores@sirat.bo', 'Activo')

INSERT INTO USUARIO VALUES (1, 1, 'cmamani', '1234', 'Activo')
INSERT INTO USUARIO VALUES (2, 2, 'mflores', 'abcd', 'Activo')

INSERT INTO DENUNCIANTE VALUES (1, 'Rosa', 'Condori', 'Limachi', 3456789, 71234567, 76543210, 'Madre', 'Zona Villa Fatima, calle 3')
INSERT INTO DENUNCIANTE VALUES (2, 'Pedro', 'Ticona', 'Apaza', 4123987, 72345678, 0, 'Padre', 'Zona 16 de Julio, El Alto')

INSERT INTO CASO VALUES (1, 'C-001', 'El menor salio de la escuela y no volvio a casa', '2026-11-20', '14:30', 'Zona Villa Fatima', 1, 'La Paz', 'Alta')
INSERT INTO CASO VALUES (2, 'C-002', 'La menor se separo de su padre en la feria', '2026-11-22', '11:00', 'Feria 16 de Julio, El Alto', 2, 'La Paz', 'Alta')
INSERT INTO CASO VALUES (3, 'C-003', 'La adolescente no regreso despues del colegio', '2026-11-25', '18:00', 'Plaza 14 de Septiembre', 3, 'Cochabamba', 'Media')

INSERT INTO ENCARGADO VALUES (1, 1)
INSERT INTO ENCARGADO VALUES (2, 2)
INSERT INTO ENCARGADO VALUES (1, 3)

INSERT INTO REPORTA VALUES (1, 1, '19:00', 'EPI Villa Fatima', '2026-11-20')
INSERT INTO REPORTA VALUES (2, 2, '13:00', 'EPI El Alto', '2026-11-22')
INSERT INTO REPORTA VALUES (2, 3, '21:00', 'FELCC Cochabamba', '2026-11-25')

INSERT INTO M_DESAPARECIDO VALUES (1, 'Juan', 'Condori', 'Limachi', 9876543, '2015-05-10', 'Masculino', 'Boliviana', 1.30, 'Tez morena, cabello corto', 'Cicatriz en la frente', 'foto_juan.jpg', '2026-11-20', 1)
INSERT INTO M_DESAPARECIDO VALUES (2, 'Lucia', 'Ticona', 'Mamani', 9123456, '2012-02-14', 'Femenino', 'Boliviana', 1.45, 'Cabello largo, ojos cafes', 'Lunar en la mejilla', 'foto_lucia.jpg', '2026-11-22', 2)
INSERT INTO M_DESAPARECIDO VALUES (3, 'Ana', 'Ticona', 'Mamani', 8456123, '2009-06-01', 'Femenino', 'Boliviana', 1.58, 'Tez clara, cabello recogido', 'Ninguna', 'foto_ana.jpg', '2026-11-25', 3)

INSERT INTO DISCAPACIDAD VALUES (1, 'Auditiva', 'Sensorial', 'Dificultad para escuchar')

INSERT INTO DETALLE_DISCAPACIDAD VALUES (1, 1, 1)

-- El caso 2 esta Resuelto: la menor fue localizada con vida
INSERT INTO CASO_LOCALIZACION VALUES (2, 'Con vida', '2026-11-24')
GO

-- ---------------------------------------------
-- 4. Consultas para probar
-- ---------------------------------------------

-- Ver todos los menores desaparecidos
SELECT * FROM M_DESAPARECIDO

-- Ver cada menor con el numero de su caso
SELECT M_DESAPARECIDO.Nombres, M_DESAPARECIDO.Apellido_P, CASO.Nro_Caso, CASO.Lugar_D
FROM M_DESAPARECIDO, CASO
WHERE M_DESAPARECIDO.ID_Caso = CASO.ID_Caso

-- Ver quien denuncio cada caso
SELECT DENUNCIANTE.Nombre, DENUNCIANTE.Vinculo, CASO.Nro_Caso, REPORTA.Fecha_de_Reporte
FROM DENUNCIANTE, REPORTA, CASO
WHERE DENUNCIANTE.ID_Denunciante = REPORTA.ID_Denunciante
  AND REPORTA.ID_Caso = CASO.ID_Caso
GO



CREATE PROCEDURE sp_Reporte_Resumen
    @Desde        DATE,
    @Hasta        DATE,
    @Departamento VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        COUNT(*)                                                         AS [Total Casos Reportados],
        ISNULL(SUM(CASE WHEN X.Grupo = 'BUSQUEDA' THEN 1 ELSE 0 END), 0) AS [En Búsqueda Activa],
        ISNULL(SUM(CASE WHEN X.Grupo = 'CON_VIDA' THEN 1 ELSE 0 END), 0) AS [Localizados con Vida],
        ISNULL(SUM(CASE WHEN X.Grupo = 'SIN_VIDA' THEN 1 ELSE 0 END), 0) AS [Localizados sin Vida],
        ISNULL(SUM(CASE WHEN X.Grupo = 'CERRADO'  THEN 1 ELSE 0 END), 0) AS [Casos Derivados / Cerrados]
    FROM (
        SELECT CASE
                   WHEN LTRIM(RTRIM(ISNULL(e.E_Resuelto, ''))) IN ('Si', 'Sí', '1')
                       THEN CASE WHEN l.Condicion = 'Sin vida' THEN 'SIN_VIDA' ELSE 'CON_VIDA' END
                   WHEN LTRIM(RTRIM(ISNULL(e.E_Cerrado, ''))) IN ('Si', 'Sí', '1')
                       THEN 'CERRADO'
                   ELSE 'BUSQUEDA'
               END AS Grupo
        FROM CASO c
        LEFT JOIN ESTADO_CASO e       ON e.ID_Estado = c.ID_Estado
        LEFT JOIN CASO_LOCALIZACION l ON l.ID_Caso   = c.ID_Caso
        WHERE c.Fecha_Caso BETWEEN @Desde AND @Hasta
          AND (@Departamento IS NULL OR c.Departamento = @Departamento)
    ) X;
END
GO

-- 5.2 Desglose por grupo etario y sexo
--     (la edad se calcula a la fecha de desaparicion)
CREATE PROCEDURE sp_Reporte_GrupoEtario
    @Desde        DATE,
    @Hasta        DATE,
    @Departamento VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    WITH Grupos AS (
        SELECT * FROM (VALUES
            (1, 'Niñas, niños y adolescentes (0 – 17 años)', 0, 17),
            (2, 'Adultos jóvenes (18 – 29 años)',            18, 29),
            (3, 'Adultos (30 – 59 años)',                    30, 59),
            (4, 'Adultos mayores (60 años o más)',           60, 200)
        ) AS G (Orden, Grupo, EdadMin, EdadMax)
    ),
    Personas AS (
        SELECT M.Genero,
               DATEDIFF(YEAR, M.Fecha_Nacimiento, ISNULL(M.Fecha_Desaparicion, C.Fecha_Caso))
               - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, M.Fecha_Nacimiento, ISNULL(M.Fecha_Desaparicion, C.Fecha_Caso)),
                                   M.Fecha_Nacimiento) > ISNULL(M.Fecha_Desaparicion, C.Fecha_Caso)
                      THEN 1 ELSE 0 END AS Edad
        FROM M_DESAPARECIDO M
        INNER JOIN CASO C ON C.ID_Caso = M.ID_Caso
        WHERE C.Fecha_Caso BETWEEN @Desde AND @Hasta
          AND (@Departamento IS NULL OR C.Departamento = @Departamento)
    ),
    Resumen AS (
        SELECT G.Orden,
               G.Grupo AS [Grupo Etario],
               SUM(CASE WHEN P.Genero = 'Femenino'  THEN 1 ELSE 0 END) AS Mujeres,
               SUM(CASE WHEN P.Genero = 'Masculino' THEN 1 ELSE 0 END) AS Hombres,
               SUM(CASE WHEN P.Edad IS NOT NULL
                         AND ISNULL(P.Genero, '') NOT IN ('Femenino', 'Masculino')
                        THEN 1 ELSE 0 END)                             AS [No Especif.],
               COUNT(P.Edad)                                           AS Total
        FROM Grupos G
        LEFT JOIN Personas P ON P.Edad BETWEEN G.EdadMin AND G.EdadMax
        GROUP BY G.Orden, G.Grupo
    )
    SELECT [Grupo Etario], Mujeres, Hombres, [No Especif.], Total
    FROM (
        SELECT * FROM Resumen
        UNION ALL
        SELECT 5, 'TOTAL GENERAL', SUM(Mujeres), SUM(Hombres), SUM([No Especif.]), SUM(Total)
        FROM Resumen
    ) X
    ORDER BY Orden;
END
GO

-- 5.3 Guardar la condicion (con vida / sin vida) de un caso resuelto
--     Si el caso ya tiene condicion la actualiza; si no, la inserta.
CREATE PROCEDURE sp_Reporte_GuardarLocalizacion
    @ID_Caso   INT,
    @Condicion VARCHAR(20),
    @Fecha     DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM CASO_LOCALIZACION WHERE ID_Caso = @ID_Caso)
        UPDATE CASO_LOCALIZACION
        SET Condicion = @Condicion, Fecha_Localizacion = @Fecha
        WHERE ID_Caso = @ID_Caso;
    ELSE
        INSERT INTO CASO_LOCALIZACION (ID_Caso, Condicion, Fecha_Localizacion)
        VALUES (@ID_Caso, @Condicion, @Fecha);
END
GO

-- ---------------------------------------------
-- 6. Probar los procedimientos (cada linea por separado)
-- ---------------------------------------------

EXEC sp_Reporte_Resumen '2026-01-01', '2026-12-31'

EXEC sp_Reporte_GrupoEtario '2026-01-01', '2026-12-31'

-- Solo un departamento
EXEC sp_Reporte_Resumen '2026-01-01', '2026-12-31', 'La Paz'
