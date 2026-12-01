CREATE TABLE schools(id TEXT PRIMARY KEY,name TEXT NOT NULL);
CREATE TABLE users(id TEXT PRIMARY KEY,school_id TEXT REFERENCES schools(id),username TEXT UNIQUE NOT NULL,name TEXT NOT NULL,role TEXT NOT NULL CHECK(role IN ('superadmin','admin','teacher','student','staff')),salt TEXT NOT NULL,password_hash TEXT NOT NULL);
CREATE TABLE sessions(token TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),expires INTEGER NOT NULL);
CREATE TABLE accounts(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),owner_id TEXT REFERENCES users(id),kind TEXT NOT NULL CHECK(kind IN ('reserve','personal','budget')),balance INTEGER NOT NULL DEFAULT 0 CHECK(balance>=0),UNIQUE(owner_id,kind));
CREATE UNIQUE INDEX one_reserve ON accounts(school_id) WHERE kind='reserve';
CREATE TABLE transfers(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),source TEXT NOT NULL REFERENCES accounts(id),destination TEXT NOT NULL REFERENCES accounts(id),amount INTEGER NOT NULL CHECK(amount>0),actor TEXT NOT NULL REFERENCES users(id),reason TEXT NOT NULL,created_at TEXT DEFAULT CURRENT_TIMESTAMP,CHECK(source<>destination));
CREATE TRIGGER transfer_validate BEFORE INSERT ON transfers BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM accounts WHERE id=NEW.source AND school_id=NEW.school_id AND balance>=NEW.amount) OR NOT EXISTS(SELECT 1 FROM accounts WHERE id=NEW.destination AND school_id=NEW.school_id) THEN RAISE(ABORT,'invalid transfer') END;
END;
CREATE TRIGGER transfer_apply AFTER INSERT ON transfers BEGIN
 UPDATE accounts SET balance=balance-NEW.amount WHERE id=NEW.source;
 UPDATE accounts SET balance=balance+NEW.amount WHERE id=NEW.destination;
END;
