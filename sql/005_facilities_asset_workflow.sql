USE [StudentAccommodationBookingDB];
GO

-- Keep inspected assets for historical records while removing them from active lists.
IF COL_LENGTH('dbo.ROOM_ASSET', 'deleted_at') IS NULL
    ALTER TABLE dbo.ROOM_ASSET ADD deleted_at DATETIME2(0) NULL;
GO

-- An approved incident remains visible on the asset until facilities handles it.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'facility_handled_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD facility_handled_at DATETIME2(0) NULL;
GO

-- Quotes already completed before this change count as facilities handling.
UPDATE dbo.ASSET_INCIDENT
SET facility_handled_at = COALESCE(reviewed_at, reported_at)
WHERE review_status = 'CONFIRMED'
  AND fault_source = 'STUDENT'
  AND compensation_amount IS NOT NULL
  AND facility_handled_at IS NULL;
GO

-- Preserve maintenance work recorded before this change.
UPDATE ai
SET facility_handled_at = work.occurred_at
FROM dbo.ASSET_INCIDENT ai
JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
CROSS APPLY (
    SELECT TOP (1) al.occurred_at
    FROM dbo.AUDIT_LOG al
    WHERE al.target_entity = 'ROOM_ASSET'
      AND al.target_key = CONVERT(varchar(100), ii.asset_id)
      AND al.action_type = 'INCIDENT_MAINTENANCE'
      AND al.occurred_at >= COALESCE(ai.reviewed_at, ai.reported_at)
    ORDER BY al.occurred_at
) work
WHERE ai.review_status = 'CONFIRMED'
  AND ai.fault_source = 'SYSTEM'
  AND ai.facility_handled_at IS NULL;
GO

-- The new UI has four visible states; legacy MISSING assets enter maintenance
-- unless an approved incident still needs handling (shown as incident in the UI).
UPDATE dbo.ROOM_ASSET
SET asset_status = 'MAINTENANCE'
WHERE asset_status = 'MISSING';
GO

UPDATE ra
SET asset_status = 'MAINTENANCE'
FROM dbo.ROOM_ASSET ra
WHERE ra.asset_status = 'ACTIVE'
  AND ra.deleted_at IS NULL
  AND EXISTS (
      SELECT 1
      FROM dbo.INSPECTION_ITEM ii
      JOIN dbo.ASSET_INCIDENT ai ON ai.inspection_item_id = ii.inspection_item_id
      WHERE ii.asset_id = ra.asset_id
        AND ai.review_status = 'CONFIRMED'
        AND ai.facility_handled_at IS NULL
  );
GO
