ALTER TABLE push_subscriptions ADD COLUMN last_rowid INTEGER NOT NULL DEFAULT 0;
UPDATE push_subscriptions SET last_rowid=(SELECT COALESCE(MAX(rowid),0) FROM transfers);
