CREATE TABLE push_subscriptions(endpoint TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,last_sent TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX push_user_idx ON push_subscriptions(user_id);
