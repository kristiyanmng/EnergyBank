CREATE TABLE school_branding(school_id TEXT PRIMARY KEY REFERENCES schools(id),logo TEXT NOT NULL);
CREATE TABLE user_avatars(user_id TEXT PRIMARY KEY REFERENCES users(id),avatar TEXT NOT NULL);
