CREATE TABLE reserve_funding(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),actor TEXT NOT NULL REFERENCES users(id),amount INTEGER NOT NULL CHECK(amount>0 AND amount<=9007199254740991),reason TEXT NOT NULL,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER reserve_funding_validate BEFORE INSERT ON reserve_funding BEGIN
SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM users WHERE id=NEW.actor AND role='superadmin') THEN RAISE(ABORT,'Forbidden') END;
SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM accounts WHERE school_id=NEW.school_id AND kind='reserve' AND balance<=9007199254740991-NEW.amount) THEN RAISE(ABORT,'Invalid reserve or balance limit') END;
END;
CREATE TRIGGER reserve_funding_apply AFTER INSERT ON reserve_funding BEGIN
UPDATE accounts SET balance=balance+NEW.amount WHERE school_id=NEW.school_id AND kind='reserve';
INSERT INTO security_audit(id,school_id,actor,target,action) VALUES('funding:'||NEW.id,NEW.school_id,NEW.actor,NEW.actor,'reserve_funding:'||NEW.amount);
END;
