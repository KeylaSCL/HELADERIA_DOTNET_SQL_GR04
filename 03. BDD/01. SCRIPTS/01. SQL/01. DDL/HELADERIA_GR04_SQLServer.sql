/* Heladeria Master Monster - GR04
   Motor: SQL Server
   Las tablas, claves, indices y comentarios se generan desde el modelo fisico (.pdm)
   con PowerDesigner; al final se agregan los complementos que el modelo no expresa
   (restricciones CHECK, indices unicos filtrados y triggers de seguridad).
   ATENCION: elimina y vuelve a crear las tablas de HeladeriaDB. */

IF DB_ID(N'HeladeriaDB') IS NULL CREATE DATABASE HeladeriaDB;
GO
USE HeladeriaDB;
SET QUOTED_IDENTIFIER ON;
GO

/* Limpieza de la version anterior (nombres sin codificar) */
DROP TABLE IF EXISTS Extra; DROP TABLE IF EXISTS SaborCono; DROP TABLE IF EXISTS SaborHelado;
DROP TABLE IF EXISTS OpcionPerfil; DROP TABLE IF EXISTS UsuarioPerfil; DROP TABLE IF EXISTS OpcionMenu;
DROP TABLE IF EXISTS Perfil; DROP TABLE IF EXISTS Usuario; DROP TABLE IF EXISTS PedidoExtra;
DROP TABLE IF EXISTS Pago; DROP TABLE IF EXISTS Pedido; DROP TABLE IF EXISTS Cliente;
DROP TABLE IF EXISTS AuditoriaSeguridad;
GO

/* Ampliacion (Gestion Heladeria, Pedido, Finanzas): se eliminan antes de recrear las tablas base */
IF OBJECT_ID('FK_SAH_PED') IS NOT NULL ALTER TABLE HEPED_PEDID DROP CONSTRAINT FK_SAH_PED;
IF OBJECT_ID('FK_SAC_PED') IS NOT NULL ALTER TABLE HEPED_PEDID DROP CONSTRAINT FK_SAC_PED;
IF OBJECT_ID('FK_PRO_PED') IS NOT NULL ALTER TABLE HEPED_PEDID DROP CONSTRAINT FK_PRO_PED;
IF OBJECT_ID('FK_IMP_PED') IS NOT NULL ALTER TABLE HEPED_PEDID DROP CONSTRAINT FK_IMP_PED;
IF OBJECT_ID('FK_EXT_PXE') IS NOT NULL ALTER TABLE HEPXE_PEDEX DROP CONSTRAINT FK_EXT_PXE;
IF OBJECT_ID('FK_MPA_PAG') IS NOT NULL ALTER TABLE HEPAG_PAGO DROP CONSTRAINT FK_MPA_PAG;
IF OBJECT_ID('FK_USU_AUD') IS NOT NULL ALTER TABLE XEAUD_AUDIT DROP CONSTRAINT FK_USU_AUD;
IF OBJECT_ID('FK_INV_EXT') IS NOT NULL ALTER TABLE HEEXT_EXTRA DROP CONSTRAINT FK_INV_EXT;
IF OBJECT_ID('FK_EPE_PED') IS NOT NULL ALTER TABLE HEPED_PEDID DROP CONSTRAINT FK_EPE_PED;
DROP TABLE IF EXISTS FICOB_COBRO; DROP TABLE IF EXISTS FICAJ_CAJA; DROP TABLE IF EXISTS FICBA_CUBAN; DROP TABLE IF EXISTS FIIMP_IMPUE;
DROP TABLE IF EXISTS HEINV_INVEN; DROP TABLE IF EXISTS HEPRO_PROMO; DROP TABLE IF EXISTS HEMPA_METPA; DROP TABLE IF EXISTS HEEPE_ESTPE;
GO

/*==============================================================*/
/* DBMS name:      Microsoft SQL Server 2012                    */
/* Created on:     20/12/2026 21:01:32                          */
/*==============================================================*/


if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('HEPAG_PAGO') and o.name = 'FK_PED_PAG')
alter table HEPAG_PAGO
   drop constraint FK_PED_PAG
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('HEPED_PEDID') and o.name = 'FK_CLI_PED')
alter table HEPED_PEDID
   drop constraint FK_CLI_PED
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('HEPXE_PEDEX') and o.name = 'FK_PED_PXE')
alter table HEPXE_PEDEX
   drop constraint FK_PED_PXE
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('XEOXP_OPCPE') and o.name = 'FK_OPC_OXP')
alter table XEOXP_OPCPE
   drop constraint FK_OPC_OXP
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('XEOXP_OPCPE') and o.name = 'FK_PER_OXP')
alter table XEOXP_OPCPE
   drop constraint FK_PER_OXP
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('XEUXP_USUPE') and o.name = 'FK_PER_UXP')
alter table XEUXP_USUPE
   drop constraint FK_PER_UXP
go

if exists (select 1
   from sys.sysreferences r join sys.sysobjects o on (o.id = r.constid and o.type = 'F')
   where r.fkeyid = object_id('XEUXP_USUPE') and o.name = 'FK_USU_UXP')
alter table XEUXP_USUPE
   drop constraint FK_USU_UXP
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HECLI_CLIEN')
            and   type = 'U')
   drop table HECLI_CLIEN
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HEEXT_EXTRA')
            and   type = 'U')
   drop table HEEXT_EXTRA
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('HEPAG_PAGO')
            and   name  = 'FK_PED_PAG_FK'
            and   indid > 0
            and   indid < 255)
   drop index HEPAG_PAGO.FK_PED_PAG_FK
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HEPAG_PAGO')
            and   type = 'U')
   drop table HEPAG_PAGO
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('HEPED_PEDID')
            and   name  = 'FK_CLI_PED_FK'
            and   indid > 0
            and   indid < 255)
   drop index HEPED_PEDID.FK_CLI_PED_FK
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HEPED_PEDID')
            and   type = 'U')
   drop table HEPED_PEDID
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('HEPXE_PEDEX')
            and   name  = 'FK_PED_PXE_FK'
            and   indid > 0
            and   indid < 255)
   drop index HEPXE_PEDEX.FK_PED_PXE_FK
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HEPXE_PEDEX')
            and   type = 'U')
   drop table HEPXE_PEDEX
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HESAC_SABCO')
            and   type = 'U')
   drop table HESAC_SABCO
go

if exists (select 1
            from  sysobjects
           where  id = object_id('HESAH_SABHE')
            and   type = 'U')
   drop table HESAH_SABHE
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEAUD_AUDIT')
            and   type = 'U')
   drop table XEAUD_AUDIT
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEOPC_OPCIO')
            and   type = 'U')
   drop table XEOPC_OPCIO
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('XEOXP_OPCPE')
            and   name  = 'FK_OPC_OXP_FK'
            and   indid > 0
            and   indid < 255)
   drop index XEOXP_OPCPE.FK_OPC_OXP_FK
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('XEOXP_OPCPE')
            and   name  = 'FK_PER_OXP_FK'
            and   indid > 0
            and   indid < 255)
   drop index XEOXP_OPCPE.FK_PER_OXP_FK
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEOXP_OPCPE')
            and   type = 'U')
   drop table XEOXP_OPCPE
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEPER_PERFI')
            and   type = 'U')
   drop table XEPER_PERFI
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEUSU_USUAR')
            and   type = 'U')
   drop table XEUSU_USUAR
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('XEUXP_USUPE')
            and   name  = 'FK_PER_UXP_FK'
            and   indid > 0
            and   indid < 255)
   drop index XEUXP_USUPE.FK_PER_UXP_FK
go

if exists (select 1
            from  sysindexes
           where  id    = object_id('XEUXP_USUPE')
            and   name  = 'FK_USU_UXP_FK'
            and   indid > 0
            and   indid < 255)
   drop index XEUXP_USUPE.FK_USU_UXP_FK
go

if exists (select 1
            from  sysobjects
           where  id = object_id('XEUXP_USUPE')
            and   type = 'U')
   drop table XEUXP_USUPE
go

/*==============================================================*/
/* Table: HECLI_CLIEN                                           */
/*==============================================================*/
create table HECLI_CLIEN (
   HECLI_CODIGO         int                  identity,
   HECLI_NOMBRE         varchar(50)          null,
   HECLI_APELLI         varchar(50)          null,
   HECLI_CORREO         varchar(100)         null,
   HECLI_CEDULA         char(10)             null,
   HECLI_FOTO           varchar(260)         null,
   XEUSU_CODIGO         int                  null,
   constraint PK_HECLI_CLIEN primary key (HECLI_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HECLI_CLIEN') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HECLI_CLIEN' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Persona que registra un pedido en el formulario público de la heladería.', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del cliente.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre del cliente.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_APELLI')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_APELLI'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Apellido del cliente.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_APELLI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_CORREO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CORREO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Correo electrónico con formato válido.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CORREO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_CEDULA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CEDULA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Cédula ecuatoriana de 10 dígitos; única cuando se ingresa.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_CEDULA'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HECLI_CLIEN')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_FOTO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_FOTO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Ruta del archivo de la foto de perfil.',
   'user', @CurrentUser, 'table', 'HECLI_CLIEN', 'column', 'HECLI_FOTO'
go

/*==============================================================*/
/* Table: HEEXT_EXTRA                                           */
/*==============================================================*/
create table HEEXT_EXTRA (
   HEEXT_CODIGO         int                  identity,
   HEEXT_NOMBRE         varchar(50)          not null,
   HEEXT_IMAGEN         varchar(260)         not null,
   HEEXT_ACTIVO         bit                  not null default 1,
   constraint PK_HEEXT_EXTRA primary key (HEEXT_CODIGO),
   constraint AK_HEEXT_EXTRA unique (HEEXT_NOMBRE)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HEEXT_EXTRA') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Catálogo de extras.', 
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEEXT_EXTRA')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEEXT_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador del extra.',
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEEXT_EXTRA')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEEXT_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre único en el catálogo.',
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEEXT_EXTRA')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEEXT_IMAGEN')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_IMAGEN'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Ruta de la imagen.',
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_IMAGEN'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEEXT_EXTRA')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEEXT_ACTIVO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_ACTIVO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Estado activo o inactivo.',
   'user', @CurrentUser, 'table', 'HEEXT_EXTRA', 'column', 'HEEXT_ACTIVO'
go

/*==============================================================*/
/* Table: HEPAG_PAGO                                            */
/*==============================================================*/
create table HEPAG_PAGO (
   HEPAG_CODIGO         int                  identity,
   HEPED_CODIGO         int                  not null,
   HEPAG_METODO         varchar(20)          not null,
   HEPAG_MONTO          decimal(10,2)        not null,
   HEPAG_ESTADO         varchar(15)          not null default 'PAGADO',
   HEPAG_FECHA          datetime             not null default getdate(),
   constraint PK_HEPAG_PAGO primary key (HEPAG_CODIGO),
   constraint AK_HEPAG_PAGO unique (HEPED_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HEPAG_PAGO') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HEPAG_PAGO' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Pago registrado de un pedido (un solo pago por pedido).', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPAG_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del pago.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPED_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del pedido.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPED_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPAG_METODO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_METODO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Método de pago: Efectivo, Tarjeta o Transferencia.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_METODO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPAG_MONTO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_MONTO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Total pagado en dólares; debe ser mayor que cero.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_MONTO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPAG_ESTADO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_ESTADO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Estado del pago.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_ESTADO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPAG_PAGO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPAG_FECHA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_FECHA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha y hora del pago.',
   'user', @CurrentUser, 'table', 'HEPAG_PAGO', 'column', 'HEPAG_FECHA'
go

/*==============================================================*/
/* Index: FK_PED_PAG_FK                                         */
/*==============================================================*/
create index FK_PED_PAG_FK on HEPAG_PAGO (
HEPED_CODIGO ASC
)
go

/*==============================================================*/
/* Table: HEPED_PEDID                                           */
/*==============================================================*/
create table HEPED_PEDID (
   HEPED_CODIGO         int                  identity,
   HECLI_CODIGO         int                  not null,
   HEPED_SABHEL         varchar(50)          not null,
   HEPED_SABCON         varchar(50)          not null,
   HEPED_FECHA          datetime             not null default getdate(),
   constraint PK_HEPED_PEDID primary key (HEPED_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HEPED_PEDID') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HEPED_PEDID' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Pedido confirmado por un cliente. Registro histórico: no se borra.', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPED_PEDID')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del pedido.',
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPED_PEDID')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HECLI_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HECLI_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del cliente.',
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HECLI_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPED_PEDID')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_SABHEL')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_SABHEL'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Sabor de helado elegido (valor histórico).',
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_SABHEL'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPED_PEDID')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_SABCON')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_SABCON'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Sabor de cono elegido (valor histórico).',
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_SABCON'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPED_PEDID')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_FECHA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_FECHA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha y hora del pedido.',
   'user', @CurrentUser, 'table', 'HEPED_PEDID', 'column', 'HEPED_FECHA'
go

/*==============================================================*/
/* Index: FK_CLI_PED_FK                                         */
/*==============================================================*/
create index FK_CLI_PED_FK on HEPED_PEDID (
HECLI_CODIGO ASC
)
go

/*==============================================================*/
/* Table: HEPXE_PEDEX                                           */
/*==============================================================*/
create table HEPXE_PEDEX (
   HEPXE_CODIGO         int                  identity,
   HEPED_CODIGO         int                  not null,
   HEPXE_EXTRA          varchar(50)          not null,
   constraint PK_HEPXE_PEDEX primary key (HEPXE_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HEPXE_PEDEX') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Cada extra elegido dentro de un pedido.', 
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPXE_PEDEX')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPXE_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPXE_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del detalle.',
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPXE_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPXE_PEDEX')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPED_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPED_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del pedido.',
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPED_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HEPXE_PEDEX')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HEPXE_EXTRA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPXE_EXTRA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre del extra elegido (valor histórico).',
   'user', @CurrentUser, 'table', 'HEPXE_PEDEX', 'column', 'HEPXE_EXTRA'
go

/*==============================================================*/
/* Index: FK_PED_PXE_FK                                         */
/*==============================================================*/
create index FK_PED_PXE_FK on HEPXE_PEDEX (
HEPED_CODIGO ASC
)
go

/*==============================================================*/
/* Table: HESAC_SABCO                                           */
/*==============================================================*/
create table HESAC_SABCO (
   HESAC_CODIGO         int                  identity,
   HESAC_NOMBRE         varchar(50)          not null,
   HESAC_IMAGEN         varchar(260)         not null,
   HESAC_ACTIVO         bit                  not null default 1,
   constraint PK_HESAC_SABCO primary key (HESAC_CODIGO),
   constraint AK_HESAC_SABCO unique (HESAC_NOMBRE)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HESAC_SABCO') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HESAC_SABCO' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Catálogo de sabores de cono.', 
   'user', @CurrentUser, 'table', 'HESAC_SABCO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAC_SABCO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAC_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador del sabor de cono.',
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAC_SABCO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAC_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre único en el catálogo.',
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAC_SABCO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAC_IMAGEN')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_IMAGEN'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Ruta de la imagen.',
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_IMAGEN'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAC_SABCO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAC_ACTIVO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_ACTIVO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Estado activo o inactivo.',
   'user', @CurrentUser, 'table', 'HESAC_SABCO', 'column', 'HESAC_ACTIVO'
go

/*==============================================================*/
/* Table: HESAH_SABHE                                           */
/*==============================================================*/
create table HESAH_SABHE (
   HESAH_CODIGO         int                  identity,
   HESAH_NOMBRE         varchar(50)          not null,
   HESAH_IMAGEN         varchar(260)         not null,
   HESAH_ACTIVO         bit                  not null default 1,
   constraint PK_HESAH_SABHE primary key (HESAH_CODIGO),
   constraint AK_HESAH_SABHE unique (HESAH_NOMBRE)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('HESAH_SABHE') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'HESAH_SABHE' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Catálogo de sabores de helado.', 
   'user', @CurrentUser, 'table', 'HESAH_SABHE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAH_SABHE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAH_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador del sabor de helado.',
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAH_SABHE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAH_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre único en el catálogo.',
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAH_SABHE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAH_IMAGEN')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_IMAGEN'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Ruta de la imagen.',
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_IMAGEN'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('HESAH_SABHE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'HESAH_ACTIVO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_ACTIVO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Estado activo o inactivo.',
   'user', @CurrentUser, 'table', 'HESAH_SABHE', 'column', 'HESAH_ACTIVO'
go

/*==============================================================*/
/* Table: XEAUD_AUDIT                                           */
/*==============================================================*/
create table XEAUD_AUDIT (
   XEAUD_CODIGO         int                  identity,
   XEAUD_TABLA          varchar(30)          not null,
   XEAUD_OPERAC         varchar(10)          not null,
   XEAUD_IDREG          int                  null,
   XEAUD_DETALL         varchar(300)         null,
   XEAUD_USUBD          varchar(128)         not null default SUSER_SNAME(),
   XEAUD_FECHA          datetime             not null default getdate(),
   constraint PK_XEAUD_AUDIT primary key (XEAUD_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEAUD_AUDIT') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Registro automático (por triggers) de los cambios de seguridad.', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del registro.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_TABLA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_TABLA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Tabla afectada.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_TABLA'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_OPERAC')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_OPERAC'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Operación: INSERT, UPDATE, DELETE, ASIGNAR o RETIRAR.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_OPERAC'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_IDREG')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_IDREG'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador del registro afectado.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_IDREG'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_DETALL')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_DETALL'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Descripción del cambio.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_DETALL'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_USUBD')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_USUBD'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Usuario de la base de datos que hizo el cambio.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_USUBD'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEAUD_AUDIT')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEAUD_FECHA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_FECHA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha y hora del cambio.',
   'user', @CurrentUser, 'table', 'XEAUD_AUDIT', 'column', 'XEAUD_FECHA'
go

/*==============================================================*/
/* Table: XEOPC_OPCIO                                           */
/*==============================================================*/
create table XEOPC_OPCIO (
   XEOPC_CODIGO         int                  identity,
   XEOPC_GRUPO          varchar(30)          not null,
   XEOPC_CATEGO         varchar(30)          null,
   XEOPC_NOMBRE         varchar(60)          not null,
   XEOPC_RUTA           varchar(120)         not null,
   XEOPC_ORDEN          int                  not null default 0,
   XEOPC_ESCOMU         bit                  not null default 0,
   XEOPC_NUEPES         bit                  not null default 0,
   constraint PK_XEOPC_OPCIO primary key (XEOPC_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEOPC_OPCIO') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Pantalla o reporte del módulo; fuente del menú dinámico.', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico de la opción.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_GRUPO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_GRUPO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Primer nivel del menú.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_GRUPO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_CATEGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_CATEGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Segundo nivel del menú.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_CATEGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Texto de la opción.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_RUTA')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_RUTA'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Controlador y acción que atienden la opción.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_RUTA'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_ORDEN')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_ORDEN'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Orden de presentación.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_ORDEN'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_ESCOMU')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_ESCOMU'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Opción común que no puede retirarse.',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_ESCOMU'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOPC_OPCIO')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_NUEPES')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_NUEPES'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Se abre en una pestaña nueva (reportes).',
   'user', @CurrentUser, 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_NUEPES'
go

/*==============================================================*/
/* Table: XEOXP_OPCPE                                           */
/*==============================================================*/
create table XEOXP_OPCPE (
   XEOXP_CODIGO         int                  identity,
   XEPER_CODIGO         int                  not null,
   XEOPC_CODIGO         int                  not null,
   XEOXP_FECASI         datetime             not null default getdate(),
   XEOXP_FECRET         datetime             null,
   constraint PK_XEOXP_OPCPE primary key (XEOXP_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEOXP_OPCPE') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Historial de opciones de cada perfil.', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOXP_OPCPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOXP_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador de la asignación.',
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOXP_OPCPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEPER_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del perfil.',
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEPER_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOXP_OPCPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOPC_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOPC_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico de la opción.',
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOPC_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOXP_OPCPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOXP_FECASI')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECASI'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha de asignación.',
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECASI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEOXP_OPCPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEOXP_FECRET')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECRET'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha de retiro; nula si está vigente.',
   'user', @CurrentUser, 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECRET'
go

/*==============================================================*/
/* Index: FK_PER_OXP_FK                                         */
/*==============================================================*/
create index FK_PER_OXP_FK on XEOXP_OPCPE (
XEPER_CODIGO ASC
)
go

/*==============================================================*/
/* Index: FK_OPC_OXP_FK                                         */
/*==============================================================*/
create index FK_OPC_OXP_FK on XEOXP_OPCPE (
XEOPC_CODIGO ASC
)
go

/*==============================================================*/
/* Table: XEPER_PERFI                                           */
/*==============================================================*/
create table XEPER_PERFI (
   XEPER_CODIGO         int                  identity,
   XEPER_NOMBRE         varchar(40)          not null,
   XEPER_OBSERV         varchar(200)         null,
   XEPER_ESSIST         bit                  not null default 0,
   constraint PK_XEPER_PERFI primary key (XEPER_CODIGO),
   constraint AK_XEPER_PERFI unique (XEPER_NOMBRE)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEPER_PERFI') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEPER_PERFI' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Grupo de permisos asignable a usuarios.', 
   'user', @CurrentUser, 'table', 'XEPER_PERFI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEPER_PERFI')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del perfil.',
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEPER_PERFI')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre único del perfil.',
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEPER_PERFI')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_OBSERV')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_OBSERV'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Observación del perfil.',
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_OBSERV'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEPER_PERFI')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_ESSIST')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_ESSIST'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Indica un perfil propio del sistema (no se elimina).',
   'user', @CurrentUser, 'table', 'XEPER_PERFI', 'column', 'XEPER_ESSIST'
go

/*==============================================================*/
/* Table: XEUSU_USUAR                                           */
/*==============================================================*/
create table XEUSU_USUAR (
   XEUSU_CODIGO         int                  identity,
   XEUSU_NOMUSU         varchar(30)          not null,
   XEUSU_NOMBRE         varchar(60)          not null,
   XEUSU_APELLI         varchar(60)          not null,
   XEUSU_CORREO         varchar(100)         not null,
   XEUSU_PASWD          varchar(200)         not null,
   XEUSU_HABILI         bit                  not null default 1,
   XEUSU_FOTO           varchar(260)         null,
   XEUSU_FECCRE        datetime             not null default getdate(),
   constraint PK_XEUSU_USUAR primary key (XEUSU_CODIGO),
   constraint AK_XEUSU_USUAR unique (XEUSU_NOMUSU)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEUSU_USUAR') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEUSU_USUAR' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Personal que inicia sesión en el módulo de administración.', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del usuario.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_NOMUSU')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_NOMUSU'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombre de usuario único.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_NOMUSU'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_NOMBRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_NOMBRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Nombres de la persona.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_NOMBRE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_APELLI')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_APELLI'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Apellidos de la persona.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_APELLI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_CORREO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_CORREO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Correo electrónico del usuario.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_CORREO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_PASWD')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_PASWD'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Contraseña cifrada (PBKDF2 con sal).',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_PASWD'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_HABILI')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_HABILI'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Estado de la cuenta.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_HABILI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUSU_USUAR')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_FECCRE')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_FECCRE'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha de creación de la cuenta.',
   'user', @CurrentUser, 'table', 'XEUSU_USUAR', 'column', 'XEUSU_FECCRE'
go

/*==============================================================*/
/* Table: XEUXP_USUPE                                           */
/*==============================================================*/
create table XEUXP_USUPE (
   XEUXP_CODIGO         int                  identity,
   XEUSU_CODIGO         int                  not null,
   XEPER_CODIGO         int                  not null,
   XEUXP_FECASI         datetime             not null default getdate(),
   XEUXP_FECRET         datetime             null,
   constraint PK_XEUXP_USUPE primary key (XEUXP_CODIGO)
)
go

if exists (select 1 from  sys.extended_properties
           where major_id = object_id('XEUXP_USUPE') and minor_id = 0)
begin 
   declare @CurrentUser sysname 
select @CurrentUser = user_name() 
execute sp_dropextendedproperty 'MS_Description',  
   'user', @CurrentUser, 'table', 'XEUXP_USUPE' 
 
end 


select @CurrentUser = user_name() 
execute sp_addextendedproperty 'MS_Description',  
   'Historial de perfiles de cada usuario.', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUXP_USUPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUXP_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador de la asignación.',
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUXP_USUPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUSU_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUSU_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del usuario.',
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUSU_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUXP_USUPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEPER_CODIGO')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEPER_CODIGO'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Identificador autonumérico del perfil.',
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEPER_CODIGO'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUXP_USUPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUXP_FECASI')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECASI'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha de asignación.',
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECASI'
go

if exists(select 1 from sys.extended_properties p where
      p.major_id = object_id('XEUXP_USUPE')
  and p.minor_id = (select c.column_id from sys.columns c where c.object_id = p.major_id and c.name = 'XEUXP_FECRET')
)
begin
   declare @CurrentUser sysname
select @CurrentUser = user_name()
execute sp_dropextendedproperty 'MS_Description', 
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECRET'

end


select @CurrentUser = user_name()
execute sp_addextendedproperty 'MS_Description', 
   'Fecha de retiro; nula si está vigente.',
   'user', @CurrentUser, 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECRET'
go

/*==============================================================*/
/* Index: FK_USU_UXP_FK                                         */
/*==============================================================*/
create index FK_USU_UXP_FK on XEUXP_USUPE (
XEUSU_CODIGO ASC
)
go

/*==============================================================*/
/* Index: FK_PER_UXP_FK                                         */
/*==============================================================*/
create index FK_PER_UXP_FK on XEUXP_USUPE (
XEPER_CODIGO ASC
)
go

alter table HEPAG_PAGO
   add constraint FK_PED_PAG foreign key (HEPED_CODIGO)
      references HEPED_PEDID (HEPED_CODIGO)
go

alter table HEPED_PEDID
   add constraint FK_CLI_PED foreign key (HECLI_CODIGO)
      references HECLI_CLIEN (HECLI_CODIGO)
go

alter table HEPXE_PEDEX
   add constraint FK_PED_PXE foreign key (HEPED_CODIGO)
      references HEPED_PEDID (HEPED_CODIGO)
go

alter table XEOXP_OPCPE
   add constraint FK_OPC_OXP foreign key (XEOPC_CODIGO)
      references XEOPC_OPCIO (XEOPC_CODIGO)
go

alter table XEOXP_OPCPE
   add constraint FK_PER_OXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO)
go

alter table XEUXP_USUPE
   add constraint FK_PER_UXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO)
go

alter table XEUXP_USUPE
   add constraint FK_USU_UXP foreign key (XEUSU_CODIGO)
      references XEUSU_USUAR (XEUSU_CODIGO)
go


/*==============================================================*/
/* Complementos del modelo                                      */
/*==============================================================*/

-- Un pago solo admite metodos validos y montos positivos
alter table HEPAG_PAGO
   add constraint CK_HEPAG_METODO check (HEPAG_METODO in (N'Efectivo', N'Tarjeta', N'Transferencia'))
go
alter table HEPAG_PAGO
   add constraint CK_HEPAG_MONTO check (HEPAG_MONTO > 0)
go

-- La cedula es unica solo cuando se ingresa
create unique index UQ_HECLI_CEDULA on HECLI_CLIEN (HECLI_CEDULA) where HECLI_CEDULA is not null
go

-- Un solo perfil vigente por usuario y sin opciones vigentes repetidas
create unique index UQ_XEUXP_VIGENTE on XEUXP_USUPE (XEUSU_CODIGO) where XEUXP_FECRET is null
go
create unique index UQ_XEOXP_VIGENTE on XEOXP_OPCPE (XEPER_CODIGO, XEOPC_CODIGO) where XEOXP_FECRET is null
go

/*==============================================================*/
/* Triggers de seguridad                                        */
/*==============================================================*/

-- Audita altas, cambios y bajas de usuarios (incluye habilitar/deshabilitar y cambio de clave)
create trigger TR_XEUSU_USUAR_AUD on XEUSU_USUAR after insert, update, delete as
begin
    set nocount on;
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEUSU_USUAR', N'INSERT', i.XEUSU_CODIGO, N'Alta de ' + i.XEUSU_NOMUSU
    from inserted i where not exists (select 1 from deleted);
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEUSU_USUAR', N'UPDATE', i.XEUSU_CODIGO,
           concat(i.XEUSU_NOMUSU,
                  case when i.XEUSU_HABILI <> d.XEUSU_HABILI then concat(N'; Habilitado ', d.XEUSU_HABILI, N'->', i.XEUSU_HABILI) else N'' end,
                  case when i.XEUSU_PASWD <> d.XEUSU_PASWD then N'; Clave cambiada' else N'' end)
    from inserted i join deleted d on d.XEUSU_CODIGO = i.XEUSU_CODIGO;
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEUSU_USUAR', N'DELETE', d.XEUSU_CODIGO, N'Baja de ' + d.XEUSU_NOMUSU
    from deleted d where not exists (select 1 from inserted);
end
go

-- Audita la asignacion y el retiro de perfiles a usuarios
create trigger TR_XEUXP_USUPE_AUD on XEUXP_USUPE after insert, update as
begin
    set nocount on;
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEUXP_USUPE', case when i.XEUXP_FECRET is null then N'ASIGNAR' else N'RETIRAR' end, i.XEUXP_CODIGO,
           concat(N'Usuario ', i.XEUSU_CODIGO, N' / Perfil ', i.XEPER_CODIGO)
    from inserted i;
end
go

-- Audita la asignacion y el retiro de opciones a perfiles
create trigger TR_XEOXP_OPCPE_AUD on XEOXP_OPCPE after insert, update as
begin
    set nocount on;
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEOXP_OPCPE', case when i.XEOXP_FECRET is null then N'ASIGNAR' else N'RETIRAR' end, i.XEOXP_CODIGO,
           concat(N'Perfil ', i.XEPER_CODIGO, N' / Opcion ', i.XEOPC_CODIGO)
    from inserted i;
end
go

-- Protege los perfiles de sistema (Administrador, Invitado): no se borran
create trigger TR_XEPER_PERFI_PRO on XEPER_PERFI instead of delete as
begin
    set nocount on;
    if exists (select 1 from deleted where XEPER_ESSIST = 1)
    begin
        raiserror (N'No se puede eliminar un perfil de sistema.', 16, 1);
        return;
    end;
    delete p from XEPER_PERFI p join deleted d on d.XEPER_CODIGO = p.XEPER_CODIGO;
    insert into XEAUD_AUDIT (XEAUD_TABLA, XEAUD_OPERAC, XEAUD_IDREG, XEAUD_DETALL)
    select N'XEPER_PERFI', N'DELETE', d.XEPER_CODIGO, N'Baja del perfil ' + d.XEPER_NOMBRE from deleted d;
end
go

/*==============================================================*/
/* Ampliacion del modelo: subsistemas Gestion Heladeria, Pedido */
/* y Finanzas (tablas agregadas al MER)                         */
/*==============================================================*/

-- Gestion Heladeria
create table HEINV_INVEN (
   HEINV_CODIGO         int                  identity,
   HEINV_NOMBRE         varchar(60)          not null,
   HEINV_UNIDAD         varchar(15)          not null,
   HEINV_STOCK          decimal(10,2)        not null default 0 check (HEINV_STOCK >= 0),
   HEINV_MINIMO         decimal(10,2)        not null default 0 check (HEINV_MINIMO >= 0),
   HEINV_ACTIVO         bit                  not null default 1,
   constraint PK_HEINV_INVEN primary key (HEINV_CODIGO),
   constraint AK_HEINV_INVEN unique (HEINV_NOMBRE)
)
go

create table HEPRO_PROMO (
   HEPRO_CODIGO         int                  identity,
   HEPRO_NOMBRE         varchar(60)          not null,
   HEPRO_DESCUE         decimal(5,2)         not null check (HEPRO_DESCUE > 0 and HEPRO_DESCUE <= 100),
   HEPRO_FECINI         date                 not null,
   HEPRO_FECFIN         date                 not null,
   HEPRO_ACTIVO         bit                  not null default 1,
   constraint PK_HEPRO_PROMO primary key (HEPRO_CODIGO),
   constraint CK_HEPRO_FECHAS check (HEPRO_FECFIN >= HEPRO_FECINI)
)
go

-- Pedido
create table HEMPA_METPA (
   HEMPA_CODIGO         int                  identity,
   HEMPA_NOMBRE         varchar(20)          not null,
   HEMPA_ACTIVO         bit                  not null default 1,
   constraint PK_HEMPA_METPA primary key (HEMPA_CODIGO),
   constraint AK_HEMPA_METPA unique (HEMPA_NOMBRE)
)
go

create table HEEPE_ESTPE (
   HEEPE_CODIGO         int                  identity,
   HEEPE_NOMBRE         varchar(20)          not null,
   constraint PK_HEEPE_ESTPE primary key (HEEPE_CODIGO),
   constraint AK_HEEPE_ESTPE unique (HEEPE_NOMBRE)
)
go

-- Todo pedido tiene un estado (1 = Registrado)
alter table HEPED_PEDID add HEEPE_CODIGO int not null constraint DF_HEPED_ESTADO default 1
go
alter table HEPED_PEDID add constraint FK_EPE_PED foreign key (HEEPE_CODIGO) references HEEPE_ESTPE (HEEPE_CODIGO)
go

-- Finanzas
create table FIIMP_IMPUE (
   FIIMP_CODIGO         int                  identity,
   FIIMP_NOMBRE         varchar(40)          not null,
   FIIMP_PORCEN         decimal(5,2)         not null check (FIIMP_PORCEN >= 0 and FIIMP_PORCEN <= 100),
   FIIMP_ACTIVO         bit                  not null default 1,
   constraint PK_FIIMP_IMPUE primary key (FIIMP_CODIGO),
   constraint AK_FIIMP_IMPUE unique (FIIMP_NOMBRE)
)
go

create table FICBA_CUBAN (
   FICBA_CODIGO         int                  identity,
   FICBA_BANCO          varchar(60)          not null,
   FICBA_NUMERO         varchar(30)          not null,
   FICBA_TIPO           varchar(10)          not null check (FICBA_TIPO in ('AHORROS', 'CORRIENTE')),
   FICBA_ACTIVO         bit                  not null default 1,
   constraint PK_FICBA_CUBAN primary key (FICBA_CODIGO),
   constraint AK_FICBA_CUBAN unique (FICBA_BANCO, FICBA_NUMERO)
)
go

-- Un cobro registra el ingreso de un pago; si fue por transferencia indica la cuenta que lo recibio
create table FICOB_COBRO (
   FICOB_CODIGO         int                  identity,
   HEPAG_CODIGO         int                  not null,
   FICBA_CODIGO         int                  null,
   FICOB_MONTO          decimal(10,2)        not null check (FICOB_MONTO > 0),
   FICOB_FECHA          datetime             not null default getdate(),
   FICOB_CONCIL         bit                  not null default 0,
   constraint PK_FICOB_COBRO primary key (FICOB_CODIGO),
   constraint AK_FICOB_COBRO unique (HEPAG_CODIGO),
   constraint FK_PAG_COB foreign key (HEPAG_CODIGO) references HEPAG_PAGO (HEPAG_CODIGO),
   constraint FK_CBA_COB foreign key (FICBA_CODIGO) references FICBA_CUBAN (FICBA_CODIGO)
)
go

create table FICAJ_CAJA (
   FICAJ_CODIGO         int                  identity,
   XEUSU_CODIGO         int                  not null,
   FICAJ_FECHA          date                 not null default getdate(),
   FICAJ_TOTAL          decimal(10,2)        not null check (FICAJ_TOTAL >= 0),
   FICAJ_OBSERV         varchar(200)         null,
   constraint PK_FICAJ_CAJA primary key (FICAJ_CODIGO),
   constraint AK_FICAJ_CAJA unique (FICAJ_FECHA),
   constraint FK_USU_CAJ foreign key (XEUSU_CODIGO) references XEUSU_USUAR (XEUSU_CODIGO)
)
go

-- Relaciones opcionales entre catalogos/finanzas y pedido, pago, auditoria (las columnas admiten nulo para no afectar datos existentes)
alter table HEPED_PEDID add HESAH_CODIGO int null, HESAC_CODIGO int null, HEPRO_CODIGO int null, FIIMP_CODIGO int null
go
alter table HEPXE_PEDEX add HEEXT_CODIGO int null
go
alter table HEPAG_PAGO add HEMPA_CODIGO int null
go
alter table XEAUD_AUDIT add XEUSU_CODIGO int null
go
alter table HEEXT_EXTRA add HEINV_CODIGO int null
go
alter table HEPED_PEDID add constraint FK_SAH_PED foreign key (HESAH_CODIGO) references HESAH_SABHE (HESAH_CODIGO)
go
alter table HEPED_PEDID add constraint FK_SAC_PED foreign key (HESAC_CODIGO) references HESAC_SABCO (HESAC_CODIGO)
go
alter table HEPED_PEDID add constraint FK_PRO_PED foreign key (HEPRO_CODIGO) references HEPRO_PROMO (HEPRO_CODIGO)
go
alter table HEPED_PEDID add constraint FK_IMP_PED foreign key (FIIMP_CODIGO) references FIIMP_IMPUE (FIIMP_CODIGO)
go
alter table HEPXE_PEDEX add constraint FK_EXT_PXE foreign key (HEEXT_CODIGO) references HEEXT_EXTRA (HEEXT_CODIGO)
go
alter table HEPAG_PAGO add constraint FK_MPA_PAG foreign key (HEMPA_CODIGO) references HEMPA_METPA (HEMPA_CODIGO)
go
alter table XEAUD_AUDIT add constraint FK_USU_AUD foreign key (XEUSU_CODIGO) references XEUSU_USUAR (XEUSU_CODIGO)
go
alter table HEEXT_EXTRA add constraint FK_INV_EXT foreign key (HEINV_CODIGO) references HEINV_INVEN (HEINV_CODIGO)
go
create index FK_SAH_PED_FK on HEPED_PEDID (HESAH_CODIGO)
go
create index FK_SAC_PED_FK on HEPED_PEDID (HESAC_CODIGO)
go
create index FK_PRO_PED_FK on HEPED_PEDID (HEPRO_CODIGO)
go
create index FK_IMP_PED_FK on HEPED_PEDID (FIIMP_CODIGO)
go
create index FK_EXT_PXE_FK on HEPXE_PEDEX (HEEXT_CODIGO)
go
create index FK_MPA_PAG_FK on HEPAG_PAGO (HEMPA_CODIGO)
go
create index FK_USU_AUD_FK on XEAUD_AUDIT (XEUSU_CODIGO)
go
create index FK_INV_EXT_FK on HEEXT_EXTRA (HEINV_CODIGO)
go
