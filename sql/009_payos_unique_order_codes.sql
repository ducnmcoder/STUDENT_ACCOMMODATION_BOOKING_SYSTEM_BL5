USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
GO

-- The local identity is only an internal row ID. A separate, unpredictable
-- order code prevents a reset database from reusing a paid payOS order code.
IF COL_LENGTH('dbo.INCIDENT_PAYMENT_ORDER', 'payos_order_code') IS NULL
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ADD payos_order_code BIGINT NULL;
GO

UPDATE dbo.INCIDENT_PAYMENT_ORDER
SET payos_order_code = order_code
WHERE payos_order_code IS NULL;
GO

IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'payos_order_code' AND is_nullable = 1
)
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ALTER COLUMN payos_order_code BIGINT NOT NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'UX_INCIDENT_PAYMENT_ORDER_payos_code'
)
    CREATE UNIQUE INDEX UX_INCIDENT_PAYMENT_ORDER_payos_code
        ON dbo.INCIDENT_PAYMENT_ORDER(payos_order_code);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'CK_INCIDENT_PAYMENT_ORDER_payos_code'
)
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ADD CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_payos_code
        CHECK (payos_order_code BETWEEN 1 AND 9007199254740991);
GO
