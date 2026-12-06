CREATE TABLE academy_progress(user_id TEXT NOT NULL REFERENCES users(id),module TEXT NOT NULL,completed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(user_id,module));
CREATE TABLE saved_recipients(user_id TEXT NOT NULL REFERENCES users(id),account_id TEXT NOT NULL REFERENCES accounts(id),PRIMARY KEY(user_id,account_id));
