CREATE TABLE service_plans(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),name TEXT NOT NULL,price INTEGER NOT NULL CHECK(price BETWEEN 1 AND 1000000),days INTEGER NOT NULL CHECK(days BETWEEN 0 AND 365),active INTEGER NOT NULL DEFAULT 1 CHECK(active IN(0,1)));
CREATE TABLE service_access(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),user_id TEXT NOT NULL REFERENCES users(id),plan_id TEXT NOT NULL REFERENCES service_plans(id),name TEXT NOT NULL,price INTEGER NOT NULL,days INTEGER NOT NULL,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,expires_at TEXT,cancelled INTEGER NOT NULL DEFAULT 0);
CREATE TRIGGER service_access_validate BEFORE INSERT ON service_access BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM service_plans WHERE id=NEW.plan_id AND school_id=NEW.school_id AND active=1 AND price=NEW.price AND days=NEW.days) THEN RAISE(ABORT,'plan changed') END;
 SELECT CASE WHEN NEW.days>0 AND EXISTS(SELECT 1 FROM service_access WHERE user_id=NEW.user_id AND plan_id=NEW.plan_id AND cancelled=0 AND expires_at>CURRENT_TIMESTAMP) THEN RAISE(ABORT,'already active') END;
END;
