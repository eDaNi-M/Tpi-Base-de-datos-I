USE biblioteca;

-- ETAPA 1 - Definicion de tablas

CREATE TABLE Libro (
  id BIGINT PRIMARY KEY,
  eliminado BOOLEAN NOT NULL DEFAULT FALSE,
  titulo VARCHAR(150) NOT NULL,
  autor VARCHAR(120) NOT NULL,
  editorial VARCHAR(100),
  anioEdicion INT,
  CHECK (anioEdicion >= 0)
);

CREATE TABLE FichaBibliografica (
  id BIGINT PRIMARY KEY,
  eliminado BOOLEAN NOT NULL DEFAULT FALSE,
  isbn VARCHAR(17) UNIQUE,
  clasificacionDewey VARCHAR(20),
  estanteria VARCHAR(20),
  idioma VARCHAR(30),
  libro_id BIGINT UNIQUE,
  FOREIGN KEY (libro_id) REFERENCES Libro(id)
);

-- Pruebas de la robustez 
-- Insertar un libro valido:

INSERT INTO Libro (id, eliminado, titulo, autor, editorial, anioEdicion)
VALUES (1, FALSE, 'Java Avanzado', 'Sergio López', 'Alfaomega', 2020);

-- Insertar una ficha bibliografica valida:

INSERT INTO FichaBibliografica (id, eliminado, isbn, clasificacionDewey, estanteria, idioma, libro_id)
VALUES (101, FALSE, '978-3-16-148410-0', '005.13', 'A3', 'Español', 1);

-- Pruebas de inserciones invalidad para probar restricciones:
-- Violación de UNIQUE de isbn

INSERT INTO FichaBibliografica (id, eliminado, isbn, clasificacionDewey, estanteria, idioma, libro_id)
VALUES (102, FALSE, '978-3-16-148410-0', '005.14', 'A4', 'Español', 1);

-- Violación de CHECK en anioEdicion
INSERT INTO Libro (id, eliminado, titulo, autor, editorial, anioEdicion)
VALUES (2, FALSE, 'Programación en C', 'Ana Ruiz', 'McGraw-Hill', -1995);

-- Violación de FOREIGN KEY (libro inexistente)

INSERT INTO FichaBibliografica (id, eliminado, isbn, clasificacionDewey, estanteria, idioma, libro_id)
VALUES (103, FALSE, '978-1-23-456789-0', '005.15', 'A5', 'Inglés', 99);

-- Violación de NOT NULL en titulo (valido para autor):

INSERT INTO Libro (id, eliminado, titulo, autor, editorial, anioEdicion)
VALUES (3, FALSE, NULL, 'Carlos Pérez', 'Pearson', 2010);

-- Vaciamos las tablas para las siguientes estapas.

DELETE FROM fichabibliografica;
DELETE FROM libro;

-- ETAPA 2 - Generación de datos masivos con SQL puro 

-- Paso 1: Crear tabla auxiliar para generación masiva

CREATE TABLE generador (
  n INT PRIMARY KEY
);

-- Insertar 10.000 números (0 a 9999)
INSERT INTO generador (n)
SELECT a.N + b.N * 10 + c.N * 100 + d.N * 1000
FROM 
  (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 
   UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
  (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 
   UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
  (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 
   UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) c,
  (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 
   UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) d;

-- Cargar tabla Libro con datos ficticios
   
INSERT INTO Libro (id, eliminado, titulo, autor, editorial, anioEdicion)
SELECT 
  n,
  FALSE,
  CONCAT('Título ', n),
  CONCAT('Autor ', MOD(n, 100)),
  CONCAT('Editorial ', MOD(n, 50)),
  1980 + MOD(n, 45)
FROM generador;

-- Cargar FichaBibliografica asociada a cada libro

INSERT INTO FichaBibliografica (id, eliminado, isbn, clasificacionDewey, estanteria, idioma, libro_id)
SELECT 
  n,
  FALSE,
  CONCAT('ISBN-', LPAD(n, 6, '0')),
  CONCAT('00', MOD(n, 100)),
  CONCAT('E', MOD(n, 20)),
  ELT(FLOOR(RAND()*5)+1, 'Español', 'Inglés', 'Francés', 'Alemán', 'Italiano'),
  n
FROM generador;

-- Generación escalonada de registros:
-- Bloque 2: 10.000–19.999
INSERT INTO generador (n)
SELECT n + 10000 FROM generador;

-- Bloque 3: 20.000–39.999
INSERT INTO generador (n)
SELECT n + 20000 FROM generador;

-- Bloque 4: 40.000–79.999
INSERT INTO generador (n)
SELECT n + 40000 FROM generador;

-- Bloque 5: 80000–159.999
INSERT INTO generador (n)
SELECT n + 80000 FROM generador;

-- Bloque 6: 160000–319.999
INSERT INTO generador (n)
SELECT n + 160000 FROM generador;

INSERT INTO Libro (id, eliminado, titulo, autor, editorial, anioEdicion)
SELECT 
  n+10000,
  FALSE,
  CONCAT('Título ', n),
  CONCAT('Autor ', MOD(n, 100)),
  CONCAT('Editorial ', MOD(n, 50)),
  1980 + MOD(n, 45)
FROM generador;

-- Cargar FichaBibliografica asociada a cada libro

INSERT INTO FichaBibliografica (id, eliminado, isbn, clasificacionDewey, estanteria, idioma, libro_id)
SELECT 
  n + 10000, -- id único
  FALSE,
  CONCAT('ISBN-', LPAD(n + 10000, 6, '0')), -- isbn único
  CONCAT('00', MOD(n + 10000, 100)),
  CONCAT('E', MOD(n + 10000, 20)),
  ELT(FLOOR(RAND()*5)+1, 'Español', 'Inglés', 'Francés', 'Alemán', 'Italiano'),

  n + 10000 -- libro_id correspondiente
FROM generador;

-- Medir tiempos de ejecución

-- Sin indice

SET PROFILING = 1;
SELECT * FROM fichaBibliografica WHERE idioma = 'Español';
SHOW PROFILES;

-- Con indice

CREATE INDEX idx_idioma ON fichaBibliografica(idioma);

SELECT * FROM fichaBibliografica WHERE idioma = 'Español';
SHOW PROFILES;

-- Indice compuesto:
SELECT *
FROM libro
WHERE editorial = 'Editorial 5'
  AND anioEdicion BETWEEN 2000 AND 2010
  AND eliminado = FALSE;
SHOW PROFILES;

CREATE INDEX idx_editorial_anio ON libro(editorial, anioEdicion);

SELECT *
FROM libro
WHERE editorial = 'Editorial 5'
  AND anioEdicion BETWEEN 2000 AND 2010
  AND eliminado = FALSE;
SHOW PROFILES;

-- ETAPA 3 - Consultas complejas y útiles a partir del CRUD inicial

-- Consulta 1: JOIN entre Libro y Fichabibliografica

SELECT 
  l.titulo,
  l.autor,
  f.isbn,
  f.idioma,
  f.estanteria
FROM Libro l
JOIN FichaBibliografica f ON l.id = f.libro_id
WHERE l.eliminado = FALSE AND f.eliminado = FALSE;

-- Consulta 2: GROUP BY + HAVING

SELECT 
  idioma,
  COUNT(*) AS cantidad
FROM FichaBibliografica
WHERE eliminado = FALSE
GROUP BY idioma
HAVING COUNT(*) > 1000;

-- Consulta 3: Subconsulta

SELECT titulo, autor
FROM Libro
WHERE id IN (
  SELECT libro_id
  FROM FichaBibliografica
  WHERE idioma = 'Español' AND eliminado = FALSE
)
AND eliminado = FALSE;

-- Vista de libros activos.

CREATE VIEW VistaLibrosActivos AS
SELECT 
  l.id,
  l.titulo,
  l.autor,
  f.isbn,
  f.clasificacionDewey,
  f.estanteria,
  f.idioma
FROM Libro l
JOIN FichaBibliografica f ON l.id = f.libro_id
WHERE l.eliminado = FALSE AND f.eliminado = FALSE;

SELECT * FROM VistaLibrosActivos WHERE idioma = 'Español';
-- Creacion de indices relevantes:

-- Índices para Libro
CREATE INDEX idx_libro_eliminado ON Libro(eliminado);

-- Índices para FichaBibliografica
CREATE INDEX idx_ficha_eliminado ON FichaBibliografica(eliminado);
CREATE INDEX idx_ficha_libro_id ON FichaBibliografica(libro_id);

SELECT l.titulo, l.autor, f.isbn, f.idioma, f.estanteria
FROM Libro l
JOIN FichaBibliografica f ON l.id = f.libro_id
WHERE l.eliminado = FALSE AND f.eliminado = FALSE;

-- Ver tiempo
SHOW PROFILES;

-- Borramos los indices para probar con otros filtros.
-- Índices para Libro
DROP INDEX idx_libro_eliminado ON Libro;
DROP INDEX idx_editorial_anio ON libro;

-- Índices para FichaBibliografica
DROP INDEX idx_ficha_eliminado ON FichaBibliografica;
DROP INDEX idx_ficha_libro_id ON FichaBibliografica;
DROP INDEX idx_idioma ON fichaBibliografica;

-- Mejora JOIN + filtro
CREATE INDEX idx_ficha_libro_eliminado ON FichaBibliografica(libro_id, eliminado);

-- Mejora filtro + orden
CREATE INDEX idx_libro_eliminado_editorial ON Libro(eliminado, editorial);

CREATE INDEX idx_idioma_eliminado ON FichaBibliografica(idioma, eliminado);
CREATE INDEX idx_ficha_libro_id_idioma ON FichaBibliografica(libro_id, idioma, eliminado);
CREATE INDEX idx_libro_eliminado ON Libro(eliminado);

SELECT l.titulo, l.autor, f.isbn, f.idioma, f.estanteria
FROM Libro l
JOIN FichaBibliografica f ON l.id = f.libro_id
WHERE l.eliminado = FALSE AND f.eliminado = FALSE;

-- Ver tiempo
SHOW PROFILES;

-- ETAPA 4 - Seguridad e integridad

-- Crear usuario
CREATE USER 'bibliotecario'@'localhost' IDENTIFIED BY 'claveSegura123';

-- Otorgar permisos limitados (solo lectura)
GRANT SELECT ON biblioteca.* TO 'bibliotecario'@'localhost';

-- Revocar permisos de modificación
REVOKE INSERT, UPDATE, DELETE ON biblioteca.* FROM 'bibliotecario'@'localhost';

-- vista suponiendo campos reservados
CREATE VIEW VistaPublicaLibros AS
SELECT 
  l.titulo,
  l.autor,
  f.idioma,
  f.estanteria
FROM Libro l
JOIN FichaBibliografica f ON l.id = f.libro_id
WHERE l.eliminado = FALSE AND f.eliminado = FALSE;

-- Intentar insertar libro con ID duplicado
INSERT INTO Libro (id, titulo, autor, editorial, anioEdicion)
VALUES (1, 'Duplicado', 'Autor X', 'Editorial X', 2020); -- Error: PK duplicada

-- Intentar insertar ficha con ISBN repetido
INSERT INTO FichaBibliografica (id, isbn, libro_id)
VALUES (700000, 'ISBN-000001', 1); -- Error: UNIQUE violado

-- Intentar insertar ficha con libro inexistente
INSERT INTO FichaBibliografica (id, isbn, libro_id)
VALUES (700001, 'ISBN-999999', 999999); -- Error: FK violada

-- Intentar insertar libro con año negativo
INSERT INTO Libro (id, titulo, autor, editorial, anioEdicion)
VALUES (700000, 'Error Año', 'Autor Y', 'Editorial Y', -5); -- Error: CHECK violado


-- ETAPA 5 - Concurrencia y transacciones

GRANT ALL PRIVILEGES ON biblioteca.* TO 'bibliotecario'@'localhost';


START TRANSACTION;

-- Bloquea el libro 1
UPDATE Libro SET titulo = 'Deadlock A - Modificado' WHERE id = 1;

-- Esperá sin hacer COMMIT

UPDATE FichaBibliografica SET estanteria = 'A2' WHERE id = 1;

SHOW ENGINE INNODB STATUS;

-- uso de READ COMMITTED y REPETEABLE READ 




SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT idioma FROM FichaBibliografica WHERE id = 302;




SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT idioma FROM FichaBibliografica WHERE id = 303;

SELECT idioma FROM FichaBibliografica WHERE id = 303;

commit;


CREATE USER 'slapuser'@'localhost' IDENTIFIED WITH mysql_native_password BY 'tu_clave_segura';
GRANT ALL PRIVILEGES ON biblioteca.* TO 'slapuser'@'localhost';
FLUSH PRIVILEGES;