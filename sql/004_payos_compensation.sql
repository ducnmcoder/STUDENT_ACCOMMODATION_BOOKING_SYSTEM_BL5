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

-- Old compensation_paid_at values came from the manual demo confirmation.
-- Only payos_verified_at may release the reputation hold from this version on.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'payos_verified_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD payos_verified_at DATETIME2(0) NULL;
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_note') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_note NVARCHAR(300) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.ASSET_INCIDENT') AND name='CK_ASSET_INCIDENT_vnd_quote')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_vnd_quote
        CHECK (compensation_amount IS NULL OR
              (compensation_amount = FLOOR(compensation_amount)
               AND compensation_amount BETWEEN 1 AND 2000000000));
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.ASSET_INCIDENT') AND name='CK_ASSET_INCIDENT_payos_verified')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_payos_verified
        CHECK (payos_verified_at IS NULL OR
              (compensation_paid_at IS NOT NULL AND compensation_amount IS NOT NULL));
GO

IF OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.INCIDENT_PAYMENT_ORDER (
        order_code BIGINT IDENTITY(1000000,1) NOT NULL PRIMARY KEY,
        incident_id BIGINT NOT NULL,
        student_id INT NOT NULL,
        amount BIGINT NOT NULL,
        status VARCHAR(20) NOT NULL,
        payment_link_id VARCHAR(64) NULL,
        checkout_url VARCHAR(500) NULL,
        qr_payload VARCHAR(1000) NULL,
        created_at DATETIME2(0) NOT NULL,
        updated_at DATETIME2(0) NOT NULL,
        paid_at DATETIME2(0) NULL,
        CONSTRAINT FK_INCIDENT_PAYMENT_ORDER_incident FOREIGN KEY (incident_id)
            REFERENCES dbo.ASSET_INCIDENT(incident_id),
        CONSTRAINT FK_INCIDENT_PAYMENT_ORDER_student FOREIGN KEY (student_id)
            REFERENCES dbo.STUDENT(account_id),
        CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_amount CHECK (amount BETWEEN 1 AND 2000000000),
        CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_status CHECK
            (status IN ('CREATING','PENDING','PAID','CANCELLED','EXPIRED','FAILED'))
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER') AND name='IX_INCIDENT_PAYMENT_ORDER_incident')
    CREATE INDEX IX_INCIDENT_PAYMENT_ORDER_incident
        ON dbo.INCIDENT_PAYMENT_ORDER(incident_id, order_code DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER') AND name='UX_INCIDENT_PAYMENT_ORDER_link')
    CREATE UNIQUE INDEX UX_INCIDENT_PAYMENT_ORDER_link
        ON dbo.INCIDENT_PAYMENT_ORDER(payment_link_id)
        WHERE payment_link_id IS NOT NULL;
GO
