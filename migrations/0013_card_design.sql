ALTER TABLE cards ADD COLUMN design TEXT NOT NULL DEFAULT 'midnight' CHECK(design IN ('midnight','orange','ocean','emerald','royal','platinum'));
