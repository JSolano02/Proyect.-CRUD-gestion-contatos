CREATE DATABASE Imitacion_Gestor_Citas

USE Imitacion_Gestor_Citas

CREATE TABLE Contactos
(
	id_contacto INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	nombre VARCHAR(30) NOT NULL,
	apellido VARCHAR(30) NULL,
	empresa VARCHAR(60) NOT NULL,
	telefono VARCHAR(11) NOT NULL,
	correo VARCHAR(50) NOT NULL
);

ALTER TABLE Contactos ADD CONSTRAINT UQ_correo
UNIQUE (correo)

CREATE TABLE Citas
(
	id_cita INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	encabezado VARCHAR(100) NOT NULL,
	fecha_cita DATETIME,
	descripcion VARCHAR(500) NOT NULL
);

CREATE TABLE Citas_Contactos
(
	id_cita INT NOT NULL,
	id_contacto INT NOT NULL,
	PRIMARY KEY(id_cita, id_contacto)
);

ALTER TABLE Citas_Contactos ADD CONSTRAINT FK_cita
FOREIGN KEY (id_cita) REFERENCES Citas(id_cita)


ALTER TABLE Citas_Contactos ADD CONSTRAINT FK_contacto
FOREIGN KEY (id_contacto) REFERENCES Contactos(id_contacto)

CREATE TABLE Contacto_historico
(
	id_his_cont INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	id_contacto INT NOT NULL,

	--VALORES ANTES
	nombreAntes VARCHAR(30) NULL,
	apellidoAntes VARCHAR(30) NULL,
	empresaAntes VARCHAR(60) NULL,
	telefonoAntes VARCHAR(11) NULL,
	correoAntes VARCHAR(50) NULL,
	
	--VALORES DESPUES
	nombreLuego VARCHAR(30) NULL,
	apellidoLuego VARCHAR(30) NULL,
	empresaLuego VARCHAR(60) NULL,
	telefonoLuego VARCHAR(11) NULL,
	correoLuego VARCHAR(50) NULL,

	--AUDITORIA
	tipo_operacion VARCHAR(10) NOT NULL 
    CHECK (tipo_operacion IN ('INSERT','UPDATE','DELETE')),
	fecha_cambio DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
	usuario SYSNAME NULL
);

CREATE TABLE Cita_historico
(
	id_his_cita INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	id_cita INT NOT NULL,

	--VALORES ANTES
	encabezadoAntes VARCHAR(100) NULL,
	fecha_citaAntes DATETIME,
	descripcionAntes VARCHAR(500) NULL,
	
	--VALORES DESPUES
	encabezadoLuego VARCHAR(100) NULL,
	fecha_citaLuego DATETIME,
	descripcionLuego VARCHAR(500) NULL,

	--AUDITORIA
	tipo_operacion VARCHAR(10) NOT NULL 
    CHECK (tipo_operacion IN ('INSERT','UPDATE','DELETE')),
	fecha_cambio DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
	usuario SYSNAME NULL
);

CREATE OR ALTER TRIGGER trg_ins_contacto ON Contactos
AFTER insert
AS
BEGIN
	INSERT INTO Contacto_historico 
	(
	id_contacto, 
	nombreLuego,apellidoLuego, empresaLuego, telefonoLuego, correoLuego, 
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	i.id_contacto, 
	i.nombre, i.apellido, i.empresa, i.telefono, i.correo, 
	'INSERT', SYSUTCDATETIME(), SUSER_SNAME()
	FROM inserted i
END

CREATE OR ALTER TRIGGER trg_del_contacto ON Contactos
AFTER delete
AS
BEGIN
	INSERT INTO Contacto_historico 
	(
	id_contacto, 
	nombreAntes,apellidoAntes, empresaAntes, telefonoAntes, correoAntes, 
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	d.id_contacto, 
	d.nombre, d.apellido, d.empresa, d.telefono, d.correo, 
	'DELETE', SYSUTCDATETIME(), SUSER_SNAME()
	FROM deleted d
END

CREATE OR ALTER TRIGGER trg_upd_contacto ON Contactos
AFTER update
AS
BEGIN
	INSERT INTO Contacto_historico 
	(
	id_contacto, 
	nombreAntes,apellidoAntes, empresaAntes, telefonoAntes, correoAntes, 
	nombreLuego, apellidoLuego, empresaLuego, telefonoLuego, correoLuego,
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	d.id_contacto, 
	d.nombre, d.apellido, d.empresa, d.telefono, d.correo, 
	i.nombre, i.apellido, i.empresa, i.telefono, i.correo,
	'UPDATE', SYSUTCDATETIME(), SUSER_SNAME()
	FROM deleted d
	JOIN inserted i
	ON d.id_contacto = i.id_contacto
END

CREATE OR ALTER TRIGGER trg_ins_cita ON Citas
AFTER insert
AS
BEGIN
	INSERT INTO Cita_historico
	(
	id_cita,
	encabezadoLuego, fecha_citaLuego, descripcionLuego,
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	i.id_cita,
	i.encabezado, i.fecha_cita , i.descripcion,
	'INSERT', SYSUTCDATETIME(), SUSER_SNAME()
	FROM inserted i
END

CREATE OR ALTER TRIGGER trg_del_cita ON Citas
AFTER delete
AS
BEGIN
	INSERT INTO Cita_historico
	(
	id_cita,
	encabezadoAntes, fecha_citaAntes, descripcionAntes,
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	d.id_cita,
	d.encabezado, d.fecha_cita , d.descripcion,
	'DELETE', SYSUTCDATETIME(), SUSER_SNAME()
	FROM deleted d
END

CREATE OR ALTER TRIGGER trg_upd_cita ON Citas
AFTER update
AS
BEGIN
	INSERT INTO Cita_historico
	(
	id_cita,
	encabezadoAntes, fecha_citaAntes, descripcionAntes,
	encabezadoLuego, fecha_citaLuego, descripcionLuego,
	tipo_operacion, fecha_cambio, usuario
	)

	SELECT
	d.id_cita,
	d.encabezado, d.fecha_cita, d.descripcion,
	i.encabezado, i.fecha_cita , i.descripcion,
	'UPDATE', SYSUTCDATETIME(), SUSER_SNAME()
	FROM deleted d
	JOIN inserted i
	ON d.id_cita = i.id_cita
END

CREATE LOGIN AdminLogin WITH PASSWORD = 'Administrador123%'
CREATE LOGIN UsuarioLogin WITH PASSWORD = 'User321@'

CREATE USER Administrador FOR LOGIN AdminLogin
CREATE USER UsuarioLector FOR LOGIN UsuarioLogin

ALTER ROLE db_datareader ADD MEMBER UsuarioLector;
ALTER ROLE db_datareader ADD MEMBER Administrador;
ALTER ROLE db_datawriter ADD MEMBER Administrador;
