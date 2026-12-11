CREATE DATABASE IF NOT EXISTS sistema_control_agua
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sistema_control_agua;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('admin', 'lector') NOT NULL DEFAULT 'lector'
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS edificios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    direccion VARCHAR(150) NOT NULL,
    zona VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS medidores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    edificio_id INT NOT NULL,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    marca VARCHAR(50) NOT NULL,
    ubicacion VARCHAR(100) NOT NULL,
    fecha_instalacion DATE NOT NULL,
    limite_m3 DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_medidores_edificio
        FOREIGN KEY (edificio_id) REFERENCES edificios(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lecturas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    medidor_id INT NOT NULL,
    usuario_id INT NOT NULL,
    fecha DATETIME NOT NULL,
    acumulado_m3 DECIMAL(12,2) NOT NULL,
    limite_m3 DECIMAL(12,2) NOT NULL,
    consumo_m3 DECIMAL(12,2) NULL,
    CONSTRAINT fk_lecturas_medidor
        FOREIGN KEY (medidor_id) REFERENCES medidores(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_lecturas_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uq_lecturas_medidor_fecha
        UNIQUE (medidor_id, fecha),
    INDEX idx_lecturas_medidor_id (medidor_id),
    INDEX idx_lecturas_usuario_id (usuario_id),
    INDEX idx_lecturas_fecha (fecha)
) ENGINE=InnoDB;
