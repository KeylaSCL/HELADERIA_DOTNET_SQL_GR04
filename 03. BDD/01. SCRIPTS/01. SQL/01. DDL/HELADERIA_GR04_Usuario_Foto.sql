-- Agrega la foto de perfil a los usuarios del sistema (bases ya creadas)
IF COL_LENGTH('XEUSU_USUAR', 'XEUSU_FOTO') IS NULL
    ALTER TABLE XEUSU_USUAR ADD XEUSU_FOTO varchar(260) NULL;
GO
