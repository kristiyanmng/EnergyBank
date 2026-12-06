CREATE TABLE totp_recovery(user_id TEXT NOT NULL REFERENCES users(id),code_hash TEXT NOT NULL,PRIMARY KEY(user_id,code_hash));
