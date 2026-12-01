# Matriz de preparación ADSO

Esta matriz traduce los 10 criterios del formato ADSO a evidencias del proyecto. Los puntos de comportamiento, puntualidad y exposición los debe completar el equipo en la sustentación; no se pueden certificar desde el código.

| Ítem | Criterio | Evidencia disponible / acción para cerrar |
|---|---|---|
| 1 | Conclusión individual verbal, actitudinal y comportamental | Cada integrante prepara una conclusión propia. Usar el guion del `MANUAL_USUARIO.md`; demostrar participación y respeto durante preguntas. |
| 2 | Interfaz navegable, responsiva, intuitiva y clara | Portada, catálogo, paneles y estilos globales. Sustentar mostrando navegación pública y los paneles en escritorio y móvil; anotar cualquier vista que no se adapte. |
| 3 | Matriz CRUD al 100% implementada con procedimientos almacenados | **Implementado en el código:** 46 procedimientos almacenados cubren CRUD de usuarios, clientes, productos, fiados, proveedores, medios de pago, roles y tipos de documento, además de compras a crédito, pagos, validaciones, perfil y cambio de clave. Los DAO, JSP y Servlet ejecutan `CALL` para las operaciones de datos. Se compiló el código Java modificado y no quedan escrituras SQL directas en DAO, JSP o Servlet. **Pendiente operativo:** importar `database/Neins_Procedimientos_CRUD.sql` en la base existente de Railway antes de desplegar el código actualizado y recorrer las operaciones en vivo. |
| 4 | Informes/reportes en PDF o Excel | Se agregó **Reportes** al panel administrador: resumen, inventario, cartera y clientes. CSV compatible con Excel y opción de imprimir/guardar PDF desde el navegador. |
| 5 | Manual de usuario socializado | `MANUAL_USUARIO.md` documenta recorridos de cliente, administrador, reportes, errores frecuentes y guion. Preparar una copia para exponer/entregar. |
| 6 | Proyecto funcionando en servidor web presencialmente | Railway: https://neins-production.up.railway.app/. El acceso público y catálogo se comprobaron previamente; antes de la sustentación revisar también login, CRUD, reportes y conexión MySQL en vivo. |
| 7 | Validación de roles y rutas de acceso | Los JSP administrativos revisados validan sesión y rol. Falta una auditoría completa de cada JSP/Servlet/API y pruebas de acceso cruzado; demostrar que cliente no puede entrar al panel administrativo antes de marcar como cerrado. |
| 8 | Puntualidad y presentación personal | Preparación del equipo el día de la sustentación; no depende del software. |
| 9 | Comunicación técnica y apropiación de cada integrante | Ensayar una explicación por integrante sobre arquitectura, base de datos, flujo CRUD, despliegue y una decisión técnica. |
| 10 | Documentación completa y coherente | Manual agregado; están también el SQL y guía de Railway. Completar ficha/número de grupo, integrantes, arquitectura, diccionario de datos y evidencias de pruebas conforme a lo que pida el instructor. |

## Orden recomendado para cerrar pendientes

1. Aplicar `database/Neins_Procedimientos_CRUD.sql` a la base existente de Railway antes de desplegar el código actualizado; las instalaciones nuevas incluyen los procedimientos en los scripts SQL completos.
2. Proteger y auditar todas las rutas JSP, Servlet y API por rol; comprobar las denegaciones con cuentas cliente y administrador.
3. Compilar, desplegar la revisión y recorrer registro, login, CRUD, compra/fiado/abono y exportación de los cuatro reportes.
4. Capturar evidencias sin credenciales visibles y completar los datos del grupo antes de entregar.
