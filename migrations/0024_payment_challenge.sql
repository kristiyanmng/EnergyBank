CREATE TABLE payment_challenges(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),session_token TEXT NOT NULL,payload TEXT NOT NULL,code_hash TEXT NOT NULL,expires INTEGER NOT NULL,attempts INTEGER NOT NULL DEFAULT 0,used INTEGER NOT NULL DEFAULT 0);
CREATE INDEX payment_challenges_expiry ON payment_challenges(expires);
