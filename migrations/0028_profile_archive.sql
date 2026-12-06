ALTER TABLE user_security ADD COLUMN archived INTEGER NOT NULL DEFAULT 0 CHECK(archived IN (0,1));
CREATE TRIGGER archived_profile_guard BEFORE UPDATE ON user_security WHEN OLD.archived=1 AND (NEW.blocked<>1 OR NEW.archived<>1) BEGIN SELECT RAISE(ABORT,'Archived profile'); END;
