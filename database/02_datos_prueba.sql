USE sistema_control_agua;

-- Contraseñas de ejemplo generadas con werkzeug.security.generate_password_hash
-- admin123 y lector123 (se pueden reemplazar al crear/seedear desde Flask)
INSERT INTO usuarios (nombre, password_hash, rol) VALUES
('admin_agua', 'scrypt:32768:8:1$ejemplo_hash_admin$1234567890abcdef', 'admin'),
('operador_musk', 'scrypt:32768:8:1$ejemplo_hash_lector$abcdef1234567890', 'lector')
ON DUPLICATE KEY UPDATE rol = VALUES(rol);

INSERT INTO edificios (nombre, direccion, zona) VALUES
('Edificio Mirador', 'Av. Arce 2450', 'Sopocachi'),
('Edificio Kantuta', 'Calle 15 de Calacoto 510', 'Calacoto')
ON DUPLICATE KEY UPDATE direccion = VALUES(direccion), zona = VALUES(zona);

INSERT INTO medidores (edificio_id, codigo, marca, ubicacion, fecha_instalacion, limite_m3)
SELECT e.id, 'musk-01', 'musk', 'Sala de bombas principal', '2025-08-01', 25.00
FROM edificios e WHERE e.nombre = 'Edificio Mirador'
UNION ALL
SELECT e.id, 'mir-02', 'mir', 'Tanque elevado', '2025-08-05', 30.00
FROM edificios e WHERE e.nombre = 'Edificio Mirador'
UNION ALL
SELECT e.id, 'musk-02', 'musk', 'Ingreso general', '2025-08-10', 20.00
FROM edificios e WHERE e.nombre = 'Edificio Kantuta'
ON DUPLICATE KEY UPDATE limite_m3 = VALUES(limite_m3);

-- Lecturas para musk-01 (consumo en 2025-11-15: 157.00 - 125.00 = 32.00 m3 -> exceso de 7.00 m3 sobre 25.00)
INSERT INTO lecturas (medidor_id, usuario_id, fecha, acumulado_m3, limite_m3, consumo_m3)
SELECT m.id, u.id, '2025-09-15 09:00:00', 80.00, 25.00, NULL
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-01' AND u.nombre = 'operador_musk'
UNION ALL
SELECT m.id, u.id, '2025-10-15 09:00:00', 102.00, 25.00, 22.00
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-01' AND u.nombre = 'operador_musk'
UNION ALL
SELECT m.id, u.id, '2025-11-05 09:00:00', 125.00, 25.00, 23.00
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-01' AND u.nombre = 'operador_musk'
UNION ALL
SELECT m.id, u.id, '2025-11-15 09:00:00', 157.00, 25.00, 32.00
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-01' AND u.nombre = 'operador_musk'
ON DUPLICATE KEY UPDATE acumulado_m3 = VALUES(acumulado_m3), consumo_m3 = VALUES(consumo_m3);

-- Lecturas adicionales para completar el periodo de noviembre en Mirador (46.00 m3 en 3 intervalos)
INSERT INTO lecturas (medidor_id, usuario_id, fecha, acumulado_m3, limite_m3, consumo_m3)
SELECT m.id, u.id, '2025-10-20 10:00:00', 50.00, 30.00, NULL
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'mir-02' AND u.nombre = 'operador_musk'
UNION ALL
SELECT m.id, u.id, '2025-11-12 10:00:00', 64.00, 30.00, 14.00
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'mir-02' AND u.nombre = 'operador_musk'
ON DUPLICATE KEY UPDATE acumulado_m3 = VALUES(acumulado_m3), consumo_m3 = VALUES(consumo_m3);

-- Lectura con exceso en Kantuta (exceso de 6.00 m3 sobre límite de 20.00 -> 26.00 m3)
INSERT INTO lecturas (medidor_id, usuario_id, fecha, acumulado_m3, limite_m3, consumo_m3)
SELECT m.id, u.id, '2025-10-01 08:30:00', 40.00, 20.00, NULL
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-02' AND u.nombre = 'operador_musk'
UNION ALL
SELECT m.id, u.id, '2025-11-01 08:30:00', 66.00, 20.00, 26.00
FROM medidores m CROSS JOIN usuarios u
WHERE m.codigo = 'musk-02' AND u.nombre = 'operador_musk'
ON DUPLICATE KEY UPDATE acumulado_m3 = VALUES(acumulado_m3), consumo_m3 = VALUES(consumo_m3);
