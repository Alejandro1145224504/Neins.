-- Neins: procedimientos almacenados para las operaciones CRUD de los DAO.
-- Compatible con MySQL 8 / Railway MySQL. Ejecutar después del esquema base.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_tipo_documento_create$$
CREATE PROCEDURE sp_tipo_documento_create(IN p_tipo VARCHAR(45)) BEGIN INSERT INTO Tipo_documento(tipo_documento) VALUES(p_tipo); END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_read$$
CREATE PROCEDURE sp_tipo_documento_read() BEGIN SELECT id_tipo_documento,tipo_documento FROM Tipo_documento ORDER BY tipo_documento; END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_update$$
CREATE PROCEDURE sp_tipo_documento_update(IN p_id INT,IN p_tipo VARCHAR(45)) BEGIN UPDATE Tipo_documento SET tipo_documento=p_tipo WHERE id_tipo_documento=p_id; END$$
DROP PROCEDURE IF EXISTS sp_tipo_documento_delete$$
CREATE PROCEDURE sp_tipo_documento_delete(IN p_id INT) BEGIN DELETE FROM Tipo_documento WHERE id_tipo_documento=p_id; END$$

DROP PROCEDURE IF EXISTS sp_rol_create$$
CREATE PROCEDURE sp_rol_create(IN p_descripcion VARCHAR(45)) BEGIN INSERT INTO roles(descripcion_roles) VALUES(p_descripcion); END$$
DROP PROCEDURE IF EXISTS sp_rol_read$$
CREATE PROCEDURE sp_rol_read() BEGIN SELECT id_roles,descripcion_roles FROM roles ORDER BY descripcion_roles; END$$
DROP PROCEDURE IF EXISTS sp_rol_update$$
CREATE PROCEDURE sp_rol_update(IN p_id INT,IN p_descripcion VARCHAR(45)) BEGIN UPDATE roles SET descripcion_roles=p_descripcion WHERE id_roles=p_id; END$$
DROP PROCEDURE IF EXISTS sp_rol_delete$$
CREATE PROCEDURE sp_rol_delete(IN p_id INT) BEGIN DELETE FROM roles WHERE id_roles=p_id; END$$

DROP PROCEDURE IF EXISTS sp_medio_pago_create$$
CREATE PROCEDURE sp_medio_pago_create(IN p_descripcion VARCHAR(45)) BEGIN INSERT INTO medio_pago(descripcion_medio_pago) VALUES(p_descripcion); END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_read$$
CREATE PROCEDURE sp_medio_pago_read() BEGIN SELECT id_medio_pago,descripcion_medio_pago FROM medio_pago ORDER BY descripcion_medio_pago; END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_update$$
CREATE PROCEDURE sp_medio_pago_update(IN p_id INT,IN p_descripcion VARCHAR(45)) BEGIN UPDATE medio_pago SET descripcion_medio_pago=p_descripcion WHERE id_medio_pago=p_id; END$$
DROP PROCEDURE IF EXISTS sp_medio_pago_delete$$
CREATE PROCEDURE sp_medio_pago_delete(IN p_id INT) BEGIN DELETE FROM medio_pago WHERE id_medio_pago=p_id; END$$

DROP PROCEDURE IF EXISTS sp_producto_create$$
CREATE PROCEDURE sp_producto_create(IN p_nombre VARCHAR(100),IN p_precio DECIMAL(10,2),IN p_stock INT) BEGIN INSERT INTO Productos(nombre,precio,stock) VALUES(p_nombre,p_precio,p_stock); END$$
DROP PROCEDURE IF EXISTS sp_producto_read$$
CREATE PROCEDURE sp_producto_read() BEGIN SELECT id_productos,nombre,precio,stock FROM Productos WHERE COALESCE(estado,1)=1 ORDER BY nombre; END$$
DROP PROCEDURE IF EXISTS sp_producto_update$$
CREATE PROCEDURE sp_producto_update(IN p_id INT,IN p_nombre VARCHAR(100),IN p_precio DECIMAL(10,2),IN p_stock INT) BEGIN UPDATE Productos SET nombre=p_nombre,precio=p_precio,stock=p_stock WHERE id_productos=p_id; END$$
DROP PROCEDURE IF EXISTS sp_producto_delete$$
CREATE PROCEDURE sp_producto_delete(IN p_id INT) BEGIN UPDATE Productos SET estado=0 WHERE id_productos=p_id; END$$

DROP PROCEDURE IF EXISTS sp_proveedor_create$$
CREATE PROCEDURE sp_proveedor_create(IN p_razon VARCHAR(100),IN p_nit VARCHAR(20)) BEGIN INSERT INTO proveedores(razon_social,nit) VALUES(p_razon,p_nit); END$$
DROP PROCEDURE IF EXISTS sp_proveedor_read$$
CREATE PROCEDURE sp_proveedor_read() BEGIN SELECT id_proveedores,razon_social,nit FROM proveedores WHERE activo=1 ORDER BY razon_social; END$$
DROP PROCEDURE IF EXISTS sp_proveedor_update$$
CREATE PROCEDURE sp_proveedor_update(IN p_id INT,IN p_razon VARCHAR(100),IN p_nit VARCHAR(20)) BEGIN UPDATE proveedores SET razon_social=p_razon,nit=p_nit WHERE id_proveedores=p_id; END$$
DROP PROCEDURE IF EXISTS sp_proveedor_delete$$
CREATE PROCEDURE sp_proveedor_delete(IN p_id INT) BEGIN UPDATE proveedores SET activo=0 WHERE id_proveedores=p_id; END$$

DROP PROCEDURE IF EXISTS sp_cliente_create$$
CREATE PROCEDURE sp_cliente_create(IN p_usuario INT,IN p_cupo DECIMAL(10,2)) BEGIN INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) VALUES(p_usuario,p_cupo,0.00); END$$
DROP PROCEDURE IF EXISTS sp_cliente_read$$
CREATE PROCEDURE sp_cliente_read() BEGIN SELECT id_cliente,id_usuarios,nombre,apellidos,identificacion,tipo_documento,telefono,correo,cupo_credito,saldo_pendiente_total FROM v_clientes_completo ORDER BY nombre,apellidos; END$$
DROP PROCEDURE IF EXISTS sp_cliente_update$$
CREATE PROCEDURE sp_cliente_update(IN p_id INT,IN p_cupo DECIMAL(10,2)) BEGIN IF p_cupo>=0 THEN UPDATE clientes SET cupo_credito=p_cupo WHERE id_cliente=p_id; ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El cupo no puede ser negativo'; END IF; END$$
DROP PROCEDURE IF EXISTS sp_cliente_delete$$
CREATE PROCEDURE sp_cliente_delete(IN p_id INT) BEGIN DELETE FROM clientes WHERE id_cliente=p_id; END$$
DROP PROCEDURE IF EXISTS sp_cliente_candidatos$$
CREATE PROCEDURE sp_cliente_candidatos() BEGIN SELECT u.id_usuarios,u.nombre,u.apellidos,u.identificacion,u.telefono,u.correo FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles LEFT JOIN clientes c ON c.id_usuario=u.id_usuarios WHERE LOWER(r.descripcion_roles)='cliente' AND c.id_cliente IS NULL ORDER BY u.nombre,u.apellidos; END$$
DROP PROCEDURE IF EXISTS sp_cliente_validar_duplicado$$
CREATE PROCEDURE sp_cliente_validar_duplicado(IN p_telefono VARCHAR(45),IN p_identificacion VARCHAR(45)) BEGIN SELECT COUNT(*) AS total FROM Usuarios WHERE telefono=p_telefono OR identificacion=p_identificacion; END$$

DROP PROCEDURE IF EXISTS sp_fiado_create$$
CREATE PROCEDURE sp_fiado_create(IN p_fecha DATE,IN p_limite DATE,IN p_pago DATE,IN p_valor DECIMAL(10,2),IN p_saldo DECIMAL(10,2),IN p_estado VARCHAR(20),IN p_cliente INT,IN p_medio INT)
BEGIN
  INSERT INTO Fiado(fecha_fiado,fecha_limite_pago,fecha_pago,valor,saldo_pendiente,estado,id_cliente,id_medio_pago)
  VALUES(p_fecha,p_limite,p_pago,p_valor,p_saldo,p_estado,p_cliente,NULLIF(p_medio,0));
  UPDATE clientes SET saldo_pendiente_total=saldo_pendiente_total+p_saldo WHERE id_cliente=p_cliente;
END$$
DROP PROCEDURE IF EXISTS sp_fiado_read$$
CREATE PROCEDURE sp_fiado_read() BEGIN SELECT id_fiado,fecha_fiado,fecha_limite_pago,fecha_pago,valor,saldo_pendiente,id_cliente,id_medio_pago FROM Fiado ORDER BY fecha_fiado DESC,id_fiado DESC; END$$
DROP PROCEDURE IF EXISTS sp_fiado_update$$
CREATE PROCEDURE sp_fiado_update(IN p_fecha DATE,IN p_limite DATE,IN p_pago DATE,IN p_valor DECIMAL(10,2),IN p_cliente INT,IN p_medio INT,IN p_id INT)
BEGIN UPDATE Fiado SET fecha_fiado=p_fecha,fecha_limite_pago=p_limite,fecha_pago=p_pago,valor=p_valor,id_cliente=p_cliente,id_medio_pago=NULLIF(p_medio,0) WHERE id_fiado=p_id; END$$
DROP PROCEDURE IF EXISTS sp_fiado_delete$$
CREATE PROCEDURE sp_fiado_delete(IN p_id INT) BEGIN DELETE FROM Fiado WHERE id_fiado=p_id; END$$

DROP PROCEDURE IF EXISTS sp_usuario_create$$
CREATE PROCEDURE sp_usuario_create(
  IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_identificacion VARCHAR(45),
  IN p_tipo_documento INT,IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_clave VARCHAR(255),
  IN p_rol INT,IN p_foto VARCHAR(255),IN p_nacimiento DATE,IN p_clave_expira DATE,
  IN p_terminos TINYINT,IN p_ip VARCHAR(45),IN p_version VARCHAR(10))
BEGIN
  INSERT INTO Usuarios(nombre,apellidos,identificacion,id_tipo_documento,correo,telefono,clave,id_roles,foto_perfil,fecha_nacimiento,clave_expira,acepto_terminos,fecha_acepto_terminos,ip_acepto_terminos,version_terminos)
  VALUES(p_nombre,p_apellidos,p_identificacion,p_tipo_documento,p_correo,p_telefono,SHA2(p_clave,256),p_rol,p_foto,p_nacimiento,p_clave_expira,p_terminos,IF(p_terminos=1,NOW(),NULL),p_ip,p_version);
  IF EXISTS(SELECT 1 FROM roles WHERE id_roles=p_rol AND LOWER(descripcion_roles)='cliente') THEN
    INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) VALUES(LAST_INSERT_ID(),0.00,0.00);
  END IF;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_read$$
CREATE PROCEDURE sp_usuario_read() BEGIN SELECT u.*,r.descripcion_roles FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles ORDER BY u.id_usuarios DESC; END$$
DROP PROCEDURE IF EXISTS sp_usuario_buscar_correo$$
CREATE PROCEDURE sp_usuario_buscar_correo(IN p_correo VARCHAR(100)) BEGIN SELECT u.*,r.descripcion_roles FROM Usuarios u JOIN roles r ON r.id_roles=u.id_roles WHERE u.correo=p_correo; END$$
DROP PROCEDURE IF EXISTS sp_usuario_update$$
CREATE PROCEDURE sp_usuario_update(
  IN p_id INT,IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_identificacion VARCHAR(45),
  IN p_tipo_documento INT,IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_clave VARCHAR(255),
  IN p_rol INT,IN p_foto VARCHAR(255),IN p_nacimiento DATE,IN p_clave_expira DATE,
  IN p_terminos TINYINT,IN p_ip VARCHAR(45),IN p_version VARCHAR(10))
BEGIN
  UPDATE Usuarios SET nombre=p_nombre,apellidos=p_apellidos,identificacion=p_identificacion,id_tipo_documento=p_tipo_documento,
    correo=p_correo,telefono=p_telefono,clave=IF(p_clave IS NULL OR p_clave='',clave,SHA2(p_clave,256)),id_roles=p_rol,
    foto_perfil=p_foto,fecha_nacimiento=p_nacimiento,clave_expira=p_clave_expira,acepto_terminos=p_terminos,
    fecha_acepto_terminos=IF(p_terminos=1 AND acepto_terminos=0,NOW(),fecha_acepto_terminos),
    ip_acepto_terminos=IF(p_terminos=1 AND (ip_acepto_terminos IS NULL OR ip_acepto_terminos=''),p_ip,ip_acepto_terminos),
    version_terminos=p_version WHERE id_usuarios=p_id;
  IF EXISTS(SELECT 1 FROM roles WHERE id_roles=p_rol AND LOWER(descripcion_roles)='cliente') THEN
    INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total)
      SELECT p_id,0.00,0.00 WHERE NOT EXISTS(SELECT 1 FROM clientes WHERE id_usuario=p_id);
  END IF;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_delete$$
CREATE PROCEDURE sp_usuario_delete(IN p_id INT)
BEGIN DELETE FROM clientes WHERE id_usuario=p_id; DELETE FROM Usuarios WHERE id_usuarios=p_id; END$$

DROP PROCEDURE IF EXISTS sp_usuario_cambiar_clave$$
CREATE PROCEDURE sp_usuario_cambiar_clave(IN p_id INT,IN p_clave VARCHAR(255))
BEGIN UPDATE Usuarios SET clave=SHA2(p_clave,256),clave_expira=DATE_ADD(CURDATE(),INTERVAL 30 DAY) WHERE id_usuarios=p_id; END$$
DROP PROCEDURE IF EXISTS sp_usuario_actualizar_perfil$$
CREATE PROCEDURE sp_usuario_actualizar_perfil(IN p_id INT,IN p_nombre VARCHAR(100),IN p_apellidos VARCHAR(45),IN p_correo VARCHAR(100),IN p_telefono VARCHAR(45),IN p_foto VARCHAR(255))
BEGIN UPDATE Usuarios SET nombre=p_nombre,apellidos=p_apellidos,correo=p_correo,telefono=p_telefono,foto_perfil=COALESCE(p_foto,foto_perfil) WHERE id_usuarios=p_id; END$$
DROP PROCEDURE IF EXISTS sp_usuario_resolver_cliente$$
CREATE PROCEDURE sp_usuario_resolver_cliente(IN p_usuario INT,OUT p_cliente INT)
BEGIN
  INSERT INTO clientes(id_usuario,cupo_credito,saldo_pendiente_total) SELECT p_usuario,0.00,0.00 WHERE NOT EXISTS(SELECT 1 FROM clientes WHERE id_usuario=p_usuario);
  SELECT id_cliente INTO p_cliente FROM clientes WHERE id_usuario=p_usuario LIMIT 1;
END$$
DROP PROCEDURE IF EXISTS sp_usuario_resolver_rol$$
CREATE PROCEDURE sp_usuario_resolver_rol(IN p_nombre VARCHAR(45),OUT p_rol INT)
BEGIN SET p_rol=NULL; SELECT id_roles INTO p_rol FROM roles WHERE LOWER(descripcion_roles)=LOWER(p_nombre) LIMIT 1; END$$
DROP PROCEDURE IF EXISTS sp_usuario_campo_duplicado$$
CREATE PROCEDURE sp_usuario_campo_duplicado(IN p_campo VARCHAR(20),IN p_valor VARCHAR(100),IN p_id_excluir INT,OUT p_total INT)
BEGIN
  IF p_campo='correo' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE correo=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSEIF p_campo='telefono' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE telefono=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSEIF p_campo='identificacion' THEN SELECT COUNT(*) INTO p_total FROM Usuarios WHERE identificacion=p_valor AND (p_id_excluir IS NULL OR id_usuarios<>p_id_excluir);
  ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Campo de validación no permitido'; END IF;
END$$

DROP PROCEDURE IF EXISTS sp_proveedor_actualizar_deuda$$
CREATE PROCEDURE sp_proveedor_actualizar_deuda(IN p_id INT,IN p_saldo DECIMAL(10,2))
BEGIN UPDATE proveedores SET saldo_deuda=p_saldo WHERE id_proveedores=p_id AND p_saldo>=0; END$$

DROP PROCEDURE IF EXISTS sp_solicitud_pago_create$$
CREATE PROCEDURE sp_solicitud_pago_create(IN p_monto DECIMAL(10,2),IN p_referencia VARCHAR(80),IN p_observaciones VARCHAR(255),IN p_fiado INT,IN p_cliente INT,IN p_medio INT,OUT p_id INT)
BEGIN
  INSERT INTO Solicitudes_Transferencia(monto,referencia,estado,observaciones,id_fiado,id_cliente,id_medio_pago)
  VALUES(p_monto,p_referencia,'Pendiente',p_observaciones,p_fiado,p_cliente,p_medio);
  SET p_id=LAST_INSERT_ID();
END$$
DROP PROCEDURE IF EXISTS sp_pago_confirmar_solicitud$$
CREATE PROCEDURE sp_pago_confirmar_solicitud(IN p_solicitud INT)
BEGIN
  DECLARE v_monto DECIMAL(10,2); DECLARE v_fiado INT; DECLARE v_cliente INT; DECLARE v_medio INT; DECLARE v_estado VARCHAR(20);
  SELECT monto,id_fiado,id_cliente,id_medio_pago,estado INTO v_monto,v_fiado,v_cliente,v_medio,v_estado FROM Solicitudes_Transferencia WHERE id_solicitud=p_solicitud FOR UPDATE;
  IF v_estado IS NULL OR LOWER(v_estado)<>'pendiente' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La solicitud ya fue procesada o no existe'; END IF;
  INSERT INTO Pagos(fecha_pago,monto,id_fiado,id_cliente,id_medio_pago,observaciones) VALUES(CURDATE(),v_monto,v_fiado,v_cliente,v_medio,CONCAT('Pago confirmado desde solicitud #',p_solicitud));
  UPDATE Solicitudes_Transferencia SET estado='Aprobado',observaciones='Pago confirmado por administración' WHERE id_solicitud=p_solicitud;
END$$

DROP PROCEDURE IF EXISTS sp_cliente_compra_create_fiado$$
CREATE PROCEDURE sp_cliente_compra_create_fiado(IN p_total DECIMAL(10,2),IN p_cliente INT,OUT p_fiado INT)
BEGIN
  INSERT INTO Fiado(fecha_fiado,fecha_limite_pago,valor,saldo_pendiente,estado,id_cliente,id_medio_pago)
  VALUES(CURDATE(),DATE_ADD(CURDATE(),INTERVAL 30 DAY),p_total,p_total,'Pendiente',p_cliente,1);
  SET p_fiado=LAST_INSERT_ID();
END$$
DROP PROCEDURE IF EXISTS sp_fiado_agregar_detalle$$
CREATE PROCEDURE sp_fiado_agregar_detalle(IN p_fiado INT,IN p_producto INT,IN p_cantidad INT,IN p_precio DECIMAL(10,2),IN p_observacion VARCHAR(255))
BEGIN INSERT INTO Detalle_Fiado(id_fiado,id_productos,cantidad,precio_venta,observacion) VALUES(p_fiado,p_producto,p_cantidad,p_precio,p_observacion); END$$
DROP PROCEDURE IF EXISTS sp_fiado_registrar_alertas$$
CREATE PROCEDURE sp_fiado_registrar_alertas(IN p_usuario INT,IN p_fiado INT,IN p_total DECIMAL(10,2),IN p_productos VARCHAR(255))
BEGIN
  DECLARE v_nombre VARCHAR(150); SELECT CONCAT(nombre,' ',apellidos) INTO v_nombre FROM Usuarios WHERE id_usuarios=p_usuario;
  INSERT INTO Alertas(tipo,descripcion,id_referencia,tabla_referencia,id_usuarios_destino)
  VALUES('nuevo_fiado',CONCAT('Registraste un fiado por $',p_total,': ',p_productos,'.'),p_fiado,'Fiado',p_usuario);
  INSERT INTO Alertas(tipo,descripcion,id_referencia,tabla_referencia,id_usuarios_destino)
  VALUES('nuevo_fiado',CONCAT('El cliente ',COALESCE(v_nombre,CONCAT('Cliente #',p_usuario)),' registró un fiado por $',p_total,': ',p_productos,'.'),p_fiado,'Fiado',NULL);
END$$

DELIMITER ;
