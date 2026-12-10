# KFC Ecuador · Base de Datos Distribuida para Kioskos de Autoservicio

Proyecto del Parcial 2 de **Gestión de Bases de Datos** (ESPE). **Grupo 4**:

- Benjamín López
- Roger Lema
- Esteban Maila
- Diego Pinto

## Arquitectura

Cada región tiene su propia base de datos en un proveedor distinto. Los kioskos guardan en la base de su región, y una base **Master** en Quito consolida los pedidos de todo el país mediante **linked servers** (modelo PULL).

| Región | Servidor | Base de datos | Kiosko |
|---|---|---|---|
| **Sierra** (Quito) | SQL Server 2019 local (`DIEGXAV`) | `KFC_Sierra` | `KIOSK-SIERRA-01` |
| **Costa** (Guayaquil) | AWS RDS · SQL Server Express | `KFC_Costa` | `KIOSK-COSTA-01` |
| **Oriente** (Tena) | Azure SQL Database (serverless) | `KFC_Amazonia` | `KIOSK-ORIENTE-01` |
| **Master** | SQL Server local (`DIEGXAV`) | `KFC_Master` | — |

- Linked servers desde `DIEGXAV`: `AWS_COSTA` y `AZURE_AMAZONIA` (driver MSOLEDBSQL, conexión cifrada).
- Sincronización: `KFC_Master.dbo.sp_SincronizarTodo` trae los pedidos con `sincronizado = 0` de cada sede, los copia a la Master (una transacción por pedido) y los marca `sincronizado = 1`. Cada ejecución queda en `LOG_SINCRONIZACION`.
- Modelo de datos: 14 tablas iguales en las tres sedes (`MATRIZ`, `SUCURSAL`, `MAQUINA`, `CATEGORIA`, `PRODUCTO`, `MODALIDAD_CONSUMO`, `METODO_PAGO`, `TIPO_COMPROBANTE`, `CLIENTE`, `PEDIDO`, `PAGO`, `COMPROBANTE_PAGO`, `CABECERA_FACTURA`, `DETALLE_FACTURA`).

## Tecnologías

- **Base de datos:** SQL Server 2019, AWS RDS, Azure SQL Database, SSMS 19.
- **Backend:** Node.js, Express, `mssql` (un pool de conexiones por región), Nodemailer (factura por correo).
- **Frontend:** React 18, Vite 6, Tailwind CSS 4.

## Estructura del repositorio

```
backend/          API Express (server.js, db.js, mailer.js)
frontend/         Kiosko en React + Vite
sql/final/        Scripts finales, en orden de ejecución (PASO_1 … PASO_8)
sql/              Versiones anteriores de los scripts (referencia)
scripts/          Utilidades para generar el catálogo y las imágenes
docs/             Evidencias, diagramas, informe y presentación
*.bat / *.ps1     Lanzadores para iniciar, detener y abrir el acceso en red
```

## Orden de los scripts SQL (`sql/final/`)

| Paso | Script | Dónde se ejecuta |
|---|---|---|
| 1 | `PASO_1_AWS_KFC_Costa.sql` | AWS RDS |
| 2 | `PASO_2_AZURE_KFC_Amazonia.sql` | Azure SQL |
| 3 | `PASO_3_LOCAL_Eliminar_kfc_pedidos.sql` | DIEGXAV |
| 4 | `PASO_4_LOCAL_KFC_Sierra.sql` | DIEGXAV |
| 5 | `PASO_5_LOCAL_KFC_Master.sql` | DIEGXAV |
| 6 | `PASO_6_LOCAL_LinkedServers_y_Sincronizacion.sql` (+ `PASO_6b`) | DIEGXAV |
| 7 | `PASO_7_LOCAL_Procedimientos_y_Vistas.sql` | DIEGXAV |
| 8 | `PASO_8_PRUEBAS_Demo.sql` | DIEGXAV |
| — | `05_Consultas_Distribuidas_1_al_10.sql` | DIEGXAV |

> En `PASO_6` hay que reemplazar `<<PASSWORD_AWS>>` y `<<PASSWORD_AZURE>>` antes de ejecutarlo. Las contraseñas reales no se suben al repositorio.

## Cómo ejecutar

1. Requisitos: Node.js 18 o superior y SQL Server con TCP/IP habilitado en el puerto 1433.
2. Copiar `backend/.env.example` a `backend/.env` y completar las credenciales de las tres sedes y del correo.
3. Instalar dependencias:
   ```powershell
   cd backend;  npm install
   cd ../frontend;  npm install
   ```
4. Doble clic en **`Iniciar KFC.bat`**: levanta el backend (`:3001`) y el frontend (`:5173`).
5. Verificar las conexiones en `http://localhost:3001/api/sedes` (las tres sedes deben salir con `ok: true`).
6. Abrir el kiosko en `http://localhost:5173`.
7. Para que otras computadoras de la misma red lo usen: **`Configurar acceso de red.bat`** (como administrador).
8. Para apagar todo: **`Detener KFC.bat`**.

> Las bases en la nube solo aceptan conexiones desde las IP autorizadas en el grupo de seguridad de AWS y en el firewall de Azure.
