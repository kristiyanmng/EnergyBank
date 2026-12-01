CREATE TABLE user_security(user_id TEXT PRIMARY KEY REFERENCES users(id),blocked INTEGER NOT NULL DEFAULT 0 CHECK(blocked IN(0,1)));
CREATE TABLE login_attempts(bucket TEXT PRIMARY KEY,attempts INTEGER NOT NULL,expires INTEGER NOT NULL);
CREATE TABLE security_audit(id TEXT PRIMARY KEY,school_id TEXT,actor TEXT NOT NULL,target TEXT NOT NULL,action TEXT NOT NULL,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX sessions_user_idx ON sessions(user_id);
