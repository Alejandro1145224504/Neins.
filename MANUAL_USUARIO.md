# Manual de usuario — Neins / Una Pa' La Sed

## Acceso

Abre el dominio público de Railway y selecciona **Iniciar sesión**. Los clientes pueden registrarse desde **Registrarme**; el catálogo público permite explorar productos sin cuenta. El acceso administrativo requiere una cuenta con el rol **administrador**. Cada persona debe usar su propia cuenta y cerrar sesión al terminar.

## Cliente

1. Regístrate con tus datos, acepta los términos y verifica el correo si el sistema lo solicita.
2. Inicia sesión. El panel de cliente muestra el cupo, saldo pendiente, compras y productos disponibles.
3. En **Productos**, agrega artículos al carrito y confirma la compra a crédito. La compra requiere cupo aprobado y disponible; el administrador debe asignar el cupo.
4. Consulta el historial y estado de tus fiados desde el panel.
5. Para pagos, genera el comprobante desde la opción de pago. El comprobante impreso o guardado como PDF es una solicitud: el saldo se actualiza cuando el establecimiento confirma el pago.
6. Usa **Recuperar contraseña** en la pantalla de inicio cuando sea necesario.

## Administrador

1. Inicia sesión con un usuario cuyo rol sea administrador. El panel administrativo centraliza los indicadores y módulos.
2. En **Productos**, crea, edita y retira productos del catálogo. Retirar conserva las referencias históricas.
3. En **Cupos de crédito**, activa fichas de cliente y asigna/modifica el cupo autorizado.
4. En **Fiados**, consulta la cartera y registra fiados o abonos. Confirma los pagos después de verificarlos.
5. Administra medios de pago, proveedores, usuarios, roles y tipos de documento desde sus módulos.
6. En **Reportes**, selecciona resumen, inventario, cartera de fiados o clientes/cupos. **Descargar CSV para Excel** genera un archivo separado por punto y coma; **Imprimir / Guardar PDF** abre el diálogo de impresión del navegador.

## Despliegue y datos

El sistema corre en Railway con Tomcat y MySQL. La aplicación debe usar las variables privadas del servicio MySQL; no se debe compartir públicamente `MYSQLPASSWORD` ni dejar habilitado el acceso público a la base. Para una instalación nueva usa `database/Neins_Railway.sql`; incluye tablas y procedimientos. Para una base que ya existe, aplica `database/Neins_Procedimientos_CRUD.sql` antes de publicar el nuevo código.

## Solución rápida de problemas

- **No inicia sesión:** revisa correo, contraseña, estado de verificación y rol asignado.
- **No abre un módulo o aparece error de base:** revisa el estado del servicio MySQL y las variables de conexión en Railway.
- **No permite comprar a crédito:** confirma que exista ficha de cliente con cupo aprobado suficiente.
- **El reporte sale vacío:** verifica que haya registros en el módulo seleccionado y vuelve a consultar.
- **Para guardar PDF:** usa el botón de impresión y selecciona “Guardar como PDF” en el navegador.

## Guion breve para la sustentación

Presenta primero el problema y el objetivo del sistema; muestra el recorrido público, el inicio de sesión con cuentas de demostración autorizadas, los paneles de cliente y administrador, el flujo de cupo/fiado/abono y los reportes. Explica qué tabla o módulo respalda cada operación. Cada integrante debe preparar una conclusión propia sobre su aporte, un aprendizaje, una limitación actual y una mejora propuesta. No expongas credenciales, variables ni datos personales reales en pantalla.
