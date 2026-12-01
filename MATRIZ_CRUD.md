# Matriz CRUD — Neins

Las consultas de escritura de la capa de aplicación llaman procedimientos almacenados; la lectura de operaciones CRUD se hace también mediante procedimientos en los DAO. Los listados auxiliares del flujo (por ejemplo, cargar el carrito o consultar el estado de una solicitud) mantienen consultas `SELECT` parametrizadas.

| Módulo | Crear | Consultar / listar | Actualizar | Eliminar / desactivar |
|---|---|---|---|---|
| Tipos de documento | `sp_tipo_documento_create` | `sp_tipo_documento_read` | `sp_tipo_documento_update` | `sp_tipo_documento_delete` |
| Roles | `sp_rol_create` | `sp_rol_read` | `sp_rol_update` | `sp_rol_delete` |
| Medios de pago | `sp_medio_pago_create` | `sp_medio_pago_read` | `sp_medio_pago_update` | `sp_medio_pago_delete` |
| Productos | `sp_producto_create` | `sp_producto_read` | `sp_producto_update` | `sp_producto_delete` (retiro lógico para conservar historial) |
| Proveedores | `sp_proveedor_create` | `sp_proveedor_read` | `sp_proveedor_update`, `sp_proveedor_actualizar_deuda` | `sp_proveedor_delete` (desactivación) |
| Clientes / cupos | `sp_cliente_create` | `sp_cliente_read`, `sp_cliente_candidatos` | `sp_cliente_update` | `sp_cliente_delete` |
| Fiados | `sp_fiado_create` | `sp_fiado_read` | `sp_fiado_update` | `sp_fiado_delete` |
| Usuarios | `sp_usuario_create` | `sp_usuario_read`, `sp_usuario_buscar_correo` | `sp_usuario_update`, `sp_usuario_actualizar_perfil`, `sp_usuario_cambiar_clave` | `sp_usuario_delete` |
| Compras de cliente | `sp_cliente_compra_create_fiado`, `sp_fiado_agregar_detalle`, `sp_fiado_registrar_alertas` | Consultas parametrizadas de carrito, stock y cupo | Las reglas actualizan cartera e inventario en la transacción y en triggers | No aplica: conserva trazabilidad de venta/fiado |
| Solicitudes de pago | `sp_solicitud_pago_create` | Consultas parametrizadas por cliente/estado | `sp_pago_confirmar_solicitud` cambia estado y crea el pago atómicamente | No aplica: se conserva el comprobante |

## Transacciones y reglas

- Los DAO de usuario, cliente y fiado llaman los procedimientos dentro de transacciones JDBC donde la operación involucra más de una tabla.
- El alta de fiado de compra se confirma junto con sus detalles y alertas; los triggers de `Detalle_Fiado` controlan stock y saldo utilizado.
- La confirmación del pago registra el pago y marca la solicitud como aprobada dentro de una transacción.
- Claves foráneas y validaciones existentes preservan historial y rechazan operaciones inválidas.

## Evidencia y publicación

- Se definieron 46 procedimientos en `database/Neins_Procedimientos_CRUD.sql`; los scripts completos de Railway y de instalación limpia los incluyen al final.
- La compilación local de la capa DAO y de los Servlet de producción finalizó correctamente con JDK 21.
- La búsqueda de instrucciones de escritura SQL directas en DAO, Servlet y JSP no encontró `INSERT`, `UPDATE`, `DELETE` ni DDL ejecutados por la aplicación fuera de los procedimientos.
- Para una base Railway ya creada, importa primero `database/Neins_Procedimientos_CRUD.sql` y luego despliega `app-source.zip`. Sin esa migración, las llamadas `CALL` fallarán.
- Falta el recorrido funcional en Railway con usuarios de demostración autorizados para completar la evidencia en vivo.
