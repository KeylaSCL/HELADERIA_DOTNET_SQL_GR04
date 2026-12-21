# Heladería Master Monster - Aplicativo (ASP.NET MVC 5 + SQL Server)

## 1. Base de datos

En SQL Server Management Studio, ejecutar en este orden (carpeta `..\03. BDD\01. SCRIPTS\01. SQL`):

1. `01. DDL\HELADERIA_GR04_SQLServer.sql` (borra y vuelve a crear las 21 tablas de `HeladeriaDB`; respaldar antes si ya hay datos)
2. `02. DML\HELADERIA_GR04_SQLServer_DML.sql` (datos iniciales)

La conexión está en `Web.config` (`Server=.`, autenticación de Windows). Si la instancia es otra,
por ejemplo SQL Express, cambiar a `Server=.\SQLEXPRESS`.

## 2. Ejecutar

Abrir `HELADERIA_GR04_CONMVC_DOTNET.sln` en Visual Studio y presionar F5 (IIS Express, puerto 50504).
La primera compilación descarga los paquetes NuGet (requiere internet).

| Módulo | Dirección |
|---|---|
| Cliente (inicia sesión y llega a escoger su helado) | http://localhost:50504/ |
| Personal (menú por subsistemas) | http://localhost:50504/Cuenta/Login |

Todos ingresan por el login (`/Cuenta/Login`). Usuarios de demostración:

| Usuario | Clave | Perfil | Al ingresar |
|---|---|---|---|
| `admin` | `Admin.2026!` | Administrador | Menú completo (cambiar la clave en Seguridad → Cambiar contraseña) |
| `monster` | `monster` | Administrador | Menú completo |
| `kcalderon` | `kcalderon` | Cliente | Directo a escoger su helado y pagar |
| `jperez` | `jperez` | Cliente | Directo a escoger su helado y pagar |

## 2.1 Menú por subsistemas

Archivo · Gestión Heladería · Seguridad · Pedido · Finanzas · Ayuda. Cada subsistema tiene
*Adm. Tablas básicas*, *Procesos* y *Reportes*. Las opciones que aún no tienen pantalla muestran
«Este módulo está en construcción». Las opciones salen de la tabla `XEOPC_OPCIO` y cada perfil ve solo las suyas.

| Subsistema | Tablas del modelo |
|---|---|
| Gestión Heladería | `HESAH_SABHE`, `HESAC_SABCO`, `HEEXT_EXTRA`, `HEINV_INVEN`, `HEPRO_PROMO` |
| Pedido | `HECLI_CLIEN`, `HEPED_PEDID`, `HEPXE_PEDEX`, `HEPAG_PAGO`, `HEMPA_METPA`, `HEEPE_ESTPE` |
| Seguridad | `XEUSU_USUAR`, `XEPER_PERFI`, `XEOPC_OPCIO`, `XEUXP_USUPE`, `XEOXP_OPCPE`, `XEAUD_AUDIT` |
| Finanzas | `FIIMP_IMPUE`, `FICBA_CUBAN`, `FICOB_COBRO`, `FICAJ_CAJA` |

Los modelos conceptual, lógico y físico (carpeta `02. MER`) incluyen las 21 tablas. Al pagar, el pedido pasa al estado *Pagado*.

## 3. Estructura

| Carpeta | Contenido |
|---|---|
| `Models` | Entidades y modelos de formularios |
| `Views` | Pantallas de ambos módulos |
| `Controllers` | Un controlador por área |
| `Datos` | Todo el SQL, con parámetros |
| `Utilidades` | Contraseñas, cédula, imágenes, permisos y menú |
| `Reportes` | Diseños RDLC (se generan en PDF) |
| `Content` | Estilos, imágenes de catálogos y fotos de perfil |

## 4. Decisiones que conviene saber

- Si la cédula ya existe, se reutiliza el cliente: solo se completan sus datos vacíos y se reemplaza la foto si sube una nueva.
- La dirección del resumen lleva una clave firmada para que nadie vea pedidos ajenos; deja de servir si se reinicia la aplicación.
- Al eliminar un perfil sin usuarios se borra también su historial de asignaciones.
- Los elementos de los catálogos y los usuarios no se borran: se **desactivan** o **activan** y conservan su historial.
- «Desconectar» y «Salir» cierran la sesión; «Conectar» comprueba la conexión con la base. Importar y exportar datos están en construcción.
