1

select pedidos.id,CONCAT(clientes.nombre,clientes.apellido) as nombre_cliente,restaurantes.nombre,CONCAT(repartidores.nombre,repartidores.apellido),pedidos.fecha_pedido,pedidos.total FROM pedidos
    -> JOIN clientes ON clientes.id=pedidos.cliente_id
    -> JOIN restaurantes ON restaurantes.id=pedidos.restaurante_id
    -> JOIN repartidores ON repartidores.id=pedidos.repartidor_id
    -> JOIN estado_pedidos ON estado_pedidos.id=pedidos.estado_pedido_id
    -> WHERE estado_pedidos.nombre='Entregado'
    -> ORDER BY fecha_pedido DESC;

2

SELECT CONCAT(nombre,apellido) as nombres,correo,telefono FROM clientes
    -> WHERE correo LIKE '%gmail.com%';

3

SELECT productos.nombre,productos.descripcion,restaurantes.nombre,productos.precio FROM productos
    -> JOIN restaurantes ON restaurantes.id=productos.restaurante_id
    -> WHERE productos.descripcion LIKE '%pollo%'
    -> ORDER BY precio DESC;


4

 SELECT productos.id as id_producto,restaurantes.nombre as nombre_restaurante,productos.nombre as nombre_producto,productos.precio,productos.disponible FROM productos
    -> JOIN restaurantes ON restaurantes.id=productos.restaurante_id
    -> WHERE productos.id NOT IN (select producto_id from detalle_pedidos)
    -> ORDER BY nombre_restaurante ASC;


5


SELECT clientes.id AS id_cliente,CONCAT(clientes.nombre, ' ', clientes.apellido) AS nombre_completo,SUM(pedidos.total) AS gasto_total FROM clientes
    -> JOIN pedidos ON pedidos.cliente_id = clientes.id
    -> GROUP BY clientes.id, clientes.nombre, clientes.apellido
    -> HAVING SUM(pedidos.total) > (SELECT AVG(gasto_cliente) FROM (SELECT SUM(total) AS gasto_cliente FROM pedidos GROUP BY cliente_id ) AS totales);

6

SELECT productos.nombre AS nombre_producto,restaurantes.nombre AS nombre_restaurante,SUM(detalle_pedidos.cantidad) AS total_unidades_vendidas,SUM(detalle_pedidos.subtotal) AS valor_total_vendido FROM detalle_pedidos
    -> JOIN productos ON detalle_pedidos.producto_id = productos.id
    -> JOIN restaurantes ON productos.restaurante_id = restaurantes.id
    -> GROUP BY productos.id, productos.nombre, restaurantes.id, restaurantes.nombre
    -> ORDER BY total_unidades_vendidas DESC
    -> LIMIT 5;


7

 SELECT CONCAT(repartidores.nombre, repartidores.apellido) AS nombre_completo,repartidores.tipo_vehiculo,COUNT(pedidos.id) AS numero_pedidos_entregados,ROUND(AVG(calificaciones.puntaje_repartidor), 2) AS calificacion_promedio FROM repartidores
    -> JOIN pedidos ON pedidos.repartidor_id = repartidores.id
    -> JOIN estado_pedidos ON pedidos.estado_pedido_id = estado_pedidos.id
    -> LEFT JOIN calificaciones ON calificaciones.pedido_id = pedidos.id
    -> WHERE estado_pedidos.nombre = 'Entregado'
    -> GROUP BY repartidores.id, repartidores.nombre, repartidores.apellido, repartidores.tipo_vehiculo
    -> ORDER BY numero_pedidos_entregados DESC;

8

SELECT pedidos.id AS numero_pedido,restaurantes.nombre AS nombre_restaurante,pedidos.total AS valor_total_pedido,ROUND((SELECT AVG(pedidos.total) FROM pedidos
    ->  WHERE pedidos.restaurante_id = restaurantes.id),2) AS promedio_restaurante FROM pedidos
    -> JOIN restaurantes ON pedidos.restaurante_id = restaurantes.id
    -> WHERE pedidos.total > (SELECT AVG(pedidos.total) FROM pedidos
    -> WHERE pedidos.restaurante_id = pedidos.restaurante_id)
    -> ORDER BY restaurantes.nombre ASC, pedidos.total DESC;


9

DELIMITER //

CREATE TRIGGER tr_detalle_pedidos_insert
AFTER INSERT ON detalle_pedidos
FOR EACH ROW
BEGIN
  UPDATE pedidos SET total = (SELECT COALESCE(SUM(detalle_pedidos.subtotal), 0)
   FROM detalle_pedidos 
   WHERE detalle_pedidos.pedido_id = NEW.pedido_id) + costo_envio WHERE id = NEW.pedido_id;
END//

DELIMITER ;

10

DELIMITER //
mysql> CREATE TRIGGER tr_pedidos_update_estado
    -> AFTER UPDATE ON pedidos
    -> FOR EACH ROW
    -> BEGIN
    -> IF OLD.estado_pedido_id <> NEW.estado_pedido_id THEN
    ->
    -> INSERT INTO auditoria_pedidos(pedido_id,estado_anterior_id,estado_nuevo_id,usuario_db,fecha_cambio)
    -> VALUES(NEW.id,OLD.estado_pedido_id,NEW.estado_pedido_id,CURRENT_USER(),NOW());
    -> END IF;
    -> END//