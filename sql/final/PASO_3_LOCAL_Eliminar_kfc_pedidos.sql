/* ============================================================================
   PASO 3 - Eliminar la base antigua kfc_pedidos (SQL Server local DIEGXAV)
   Se reemplaza por KFC_Sierra (nodo Sierra) + KFC_Master (consolidada).
   ATENCIÓN: borrar una base NO se puede deshacer.
   Si quieres guardar una copia antes, quita los comentarios del BACKUP.
   ============================================================================ */
USE master;
GO

-- (Opcional) Respaldo antes de borrar:
-- BACKUP DATABASE kfc_pedidos TO DISK = N'C:\Temp\kfc_pedidos_respaldo.bak' WITH INIT;
-- GO

IF DB_ID(N'kfc_pedidos') IS NOT NULL
BEGIN
    ALTER DATABASE kfc_pedidos SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE kfc_pedidos;
    PRINT 'kfc_pedidos eliminada.';
END
ELSE
    PRINT 'kfc_pedidos no existe, nada que borrar.';
GO
