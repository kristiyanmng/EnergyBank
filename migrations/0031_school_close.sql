CREATE TABLE closed_schools(school_id TEXT PRIMARY KEY REFERENCES schools(id),actor TEXT NOT NULL REFERENCES users(id),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER closed_school_apply AFTER INSERT ON closed_schools BEGIN
INSERT INTO user_security(user_id,blocked,archived) SELECT id,1,1 FROM users WHERE school_id=NEW.school_id ON CONFLICT(user_id) DO UPDATE SET blocked=1,archived=1;
UPDATE cards SET status='blocked' WHERE account_id IN (SELECT id FROM accounts WHERE school_id=NEW.school_id);
DELETE FROM sessions WHERE user_id IN (SELECT id FROM users WHERE school_id=NEW.school_id);
DELETE FROM payment_challenges WHERE user_id IN (SELECT id FROM users WHERE school_id=NEW.school_id);
INSERT INTO security_audit(id,school_id,actor,target,action) VALUES('school-close:'||NEW.school_id,NEW.school_id,NEW.actor,NEW.actor,'school_close');
END;
CREATE TRIGGER closed_school_transfer BEFORE INSERT ON transfers WHEN EXISTS(SELECT 1 FROM closed_schools WHERE school_id=NEW.school_id) BEGIN SELECT RAISE(ABORT,'Closed school'); END;
CREATE TRIGGER closed_school_funding BEFORE INSERT ON reserve_funding WHEN EXISTS(SELECT 1 FROM closed_schools WHERE school_id=NEW.school_id) BEGIN SELECT RAISE(ABORT,'Closed school'); END;
CREATE TRIGGER closed_school_user BEFORE INSERT ON users WHEN EXISTS(SELECT 1 FROM closed_schools WHERE school_id=NEW.school_id) BEGIN SELECT RAISE(ABORT,'Closed school'); END;
