-- EJERCICIO 1
-- 1. Contactos de oficina
SELECT officeCode, phone
FROM offices;

-- 2. Detectives de correo electrónico
SELECT employeeNumber, firstName, lastName, email
FROM employees
WHERE email LIKE '%.es';

-- 3. Estado de confusión
SELECT customerNumber, customerName, city, country
FROM customers
WHERE state IS NULL;

-- 4. Grandes gastadores
SELECT customerNumber, checkNumber, paymentDate, amount
FROM payments
WHERE amount > 20000;

-- 5. Grandes gastadores de 2005
SELECT customerNumber, checkNumber, paymentDate, amount
FROM payments
WHERE amount > 20000
  AND YEAR(paymentDate) = 2005;
  
-- 6. Detalles distintos
SELECT DISTINCT productCode
FROM orderdetails;  

-- 7. Estadísticas globales de compradores
SELECT country, COUNT(customerNumber) AS total_customers
FROM customers
GROUP BY country
ORDER BY total_customers DESC;

-- EJERCICIO 2
-- 1. Descripción de línea de producto más larga
SELECT productLine, LENGTH(textDescription) AS desc_length
FROM productlines
ORDER BY desc_length DESC
LIMIT 1;

-- 2. Recuento de clientes de oficina
SELECT o.officeCode, o.city, COUNT(c.customerNumber) AS total_customers
FROM offices o
JOIN employees e ON o.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
GROUP BY o.officeCode, o.city;

-- 3. Día de mayores ventas de automóviles
SELECT DAYNAME(o.orderDate) AS dia_semana, COUNT(*) AS total_ventas
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
WHERE p.productLine = 'Classic Cars'
GROUP BY dia_semana
ORDER BY total_ventas DESC
LIMIT 1;

-- 4. Corrección de datos territoriales faltantes
SELECT officeCode,
       city,
       CASE WHEN territory IS NULL OR territory = 'NA' 
            THEN 'USA'
            ELSE territory
       END AS territory_corrected
FROM offices;

-- 5. Estadísticas de empleados de la familia Patterson
SELECT YEAR(o.orderDate) AS anio,
       MONTH(o.orderDate) AS mes,
       AVG(od.priceEach * od.quantityOrdered) AS promedio_carrito,
       SUM(od.quantityOrdered) AS total_articulos
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN customers c ON o.customerNumber = c.customerNumber
JOIN employees e ON c.salesRepEmployeeNumber = e.employeeNumber
WHERE (e.lastName = 'Patterson')
  AND YEAR(o.orderDate) IN (2004, 2005)
GROUP BY anio, mes;

-- EJERCICIO 3
-- 1. Análisis de compras anuales (con subconsulta)
SELECT anio, mes,
       AVG(total_carrito) AS promedio_carrito,
       SUM(total_articulos) AS total_articulos
FROM (
    SELECT YEAR(o.orderDate) AS anio,
           MONTH(o.orderDate) AS mes,
           o.orderNumber,
           SUM(od.priceEach * od.quantityOrdered) AS total_carrito,
           SUM(od.quantityOrdered) AS total_articulos
    FROM orders o
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    JOIN customers c ON o.customerNumber = c.customerNumber
    WHERE c.salesRepEmployeeNumber IN (
        SELECT employeeNumber FROM employees WHERE lastName = 'Patterson'
    )
      AND YEAR(o.orderDate) IN (2004, 2005)
    GROUP BY o.orderNumber, anio, mes
) sub
GROUP BY anio, mes
ORDER BY anio, mes;

-- 2. Viaje a la oficina
SELECT DISTINCT o.officeCode, o.city, o.country
FROM offices o
JOIN employees e ON o.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
WHERE c.state IS NULL;
