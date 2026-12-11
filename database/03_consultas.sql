USE sistema_control_agua;

-- 1. Registrar/consultar edificios y medidores (incluyendo medidores de marca musk / código musk-01)
SELECT e.id AS edificio_id, e.nombre AS edificio, e.direccion, e.zona,
       m.id AS medidor_id, m.codigo, m.marca, m.ubicacion, m.fecha_instalacion, m.limite_m3
FROM edificios e
JOIN medidores m ON m.edificio_id = e.id
ORDER BY e.nombre, m.codigo;

-- 2. Historial de lecturas periódicas filtrado por código (ej. musk-01) y ordenado por fecha
SELECT l.id, m.codigo, m.marca, e.nombre AS edificio, u.nombre AS autor,
       l.fecha, l.acumulado_m3, l.limite_m3, l.consumo_m3
FROM lecturas l
JOIN medidores m ON m.id = l.medidor_id
JOIN edificios e ON e.id = m.edificio_id
JOIN usuarios u ON u.id = l.usuario_id
WHERE m.codigo = 'musk-01'
ORDER BY l.fecha ASC, l.id ASC;

-- 3. Consumo entre lecturas consecutivas (comparando con lectura anterior del mismo medidor)
SELECT l.id, m.codigo, m.marca, l.fecha,
       prev_l.acumulado_m3 AS lectura_anterior_m3,
       l.acumulado_m3 AS lectura_actual_m3,
       COALESCE(l.consumo_m3, l.acumulado_m3 - prev_l.acumulado_m3) AS consumo_calculado_m3
FROM lecturas l
JOIN medidores m ON m.id = l.medidor_id
LEFT JOIN lecturas prev_l
  ON prev_l.medidor_id = l.medidor_id
 AND prev_l.fecha = (
     SELECT MAX(l2.fecha)
     FROM lecturas l2
     WHERE l2.medidor_id = l.medidor_id
       AND l2.fecha < l.fecha
 )
ORDER BY m.codigo, l.fecha ASC;

-- 4. Identificar intervalos/periodos donde el consumo supera el límite establecido
SELECT e.nombre AS edificio, m.codigo, m.marca, l.fecha,
       COALESCE(l.consumo_m3, 0.00) AS consumo_m3,
       l.limite_m3,
       (COALESCE(l.consumo_m3, 0.00) - l.limite_m3) AS exceso_m3
FROM lecturas l
JOIN medidores m ON m.id = l.medidor_id
JOIN edificios e ON e.id = m.edificio_id
WHERE COALESCE(l.consumo_m3, 0.00) > l.limite_m3
ORDER BY exceso_m3 DESC, l.fecha ASC;

-- 5a. Reporte por edificio y mes calendario (%Y-%m)
SELECT e.nombre AS edificio,
       DATE_FORMAT(l.fecha, '%Y-%m') AS mes,
       COUNT(l.consumo_m3) AS cantidad_intervalos,
       COALESCE(SUM(l.consumo_m3), 0.00) AS consumo_total_m3
FROM lecturas l
JOIN medidores m ON m.id = l.medidor_id
JOIN edificios e ON e.id = m.edificio_id
GROUP BY e.id, e.nombre, DATE_FORMAT(l.fecha, '%Y-%m')
ORDER BY e.nombre, mes;

-- 5b. Reporte por edificio y rango de fechas/periodo (ej. Edificio Mirador entre 2025-11-01 y 2025-11-30)
SELECT e.nombre AS edificio,
       COUNT(l.consumo_m3) AS cantidad_intervalos,
       COALESCE(SUM(l.consumo_m3), 0.00) AS consumo_periodo_m3
FROM lecturas l
JOIN medidores m ON m.id = l.medidor_id
JOIN edificios e ON e.id = m.edificio_id
WHERE e.nombre = 'Edificio Mirador'
  AND l.fecha BETWEEN '2025-11-01 00:00:00' AND '2025-11-30 23:59:59'
GROUP BY e.id, e.nombre;
