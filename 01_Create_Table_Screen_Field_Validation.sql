USE [DEMobile_DEV];
GO

/*
  Table  : dbo.Screen_Field_Validation
  Purpose: Field validation rules for the mobile app screens, loaded from the
           DACSES DSD screen element matrix. The API reads this table to build
           the fieldValidations JSON. One row per validation rule (message).
  Note   : client_Id + version let the same table hold other states later.
*/
IF OBJECT_ID(N'dbo.Screen_Field_Validation', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Screen_Field_Validation
    (
        rule_id                  INT IDENTITY(1,1) NOT NULL,
        client_Id                VARCHAR(30)    NOT NULL,   -- state name, e.g. DELAWARE
        [version]                VARCHAR(10)    NOT NULL,   -- config version, e.g. 1.0
        screen_name              NVARCHAR(300)  NOT NULL,   -- DSD screen description
        screen_key               VARCHAR(100)   NOT NULL,   -- key used in the API JSON
        screen_element           NVARCHAR(250)  NOT NULL,   -- field label from the DSD
        error_code               VARCHAR(10)    NULL,       -- DSD error code, e.g. E0076
        error_message            NVARCHAR(500)  NOT NULL,   -- DSD message text
        FrontEndValidation_INDC  BIT            NOT NULL,   -- 1 = UI-only check, 0 = needs database
        min_length               INT            NULL,
        max_length               INT            NULL,       -- DSD size
        mandatory_field          BIT            NOT NULL,   -- 1 when DSD mode flag is R
        inquire_mode             CHAR(1)        NULL,       -- R = required, O = optional, D = display
        add_mode                 CHAR(1)        NULL,
        update_mode              CHAR(1)        NULL,
        delete_mode              CHAR(1)        NULL,
        CONSTRAINT PK_Screen_Field_Validation PRIMARY KEY CLUSTERED (rule_id),
        CONSTRAINT CK_SFV_modes CHECK (
            (inquire_mode IS NULL OR inquire_mode IN ('R','O','D')) AND
            (add_mode     IS NULL OR add_mode     IN ('R','O','D')) AND
            (update_mode  IS NULL OR update_mode  IN ('R','O','D')) AND
            (delete_mode  IS NULL OR delete_mode  IN ('R','O','D')))
    );

    -- API read path: client + version + screen, front-end rules only
    CREATE NONCLUSTERED INDEX IX_SFV_Client_Version_Screen
        ON dbo.Screen_Field_Validation (client_Id, [version], screen_key, FrontEndValidation_INDC)
        INCLUDE (screen_element, error_code, error_message, min_length, max_length, mandatory_field);
END
GO
