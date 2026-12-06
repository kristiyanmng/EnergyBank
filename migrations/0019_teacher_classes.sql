CREATE TABLE teacher_classes(teacher_id TEXT NOT NULL REFERENCES users(id),class_id TEXT NOT NULL REFERENCES school_classes(id),PRIMARY KEY(teacher_id,class_id));
CREATE INDEX teacher_classes_class ON teacher_classes(class_id);
CREATE TRIGGER teacher_budget_class_guard BEFORE INSERT ON transfers WHEN EXISTS(SELECT 1 FROM accounts WHERE id=NEW.source AND kind='budget') BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM accounts s JOIN teacher_classes tc ON tc.teacher_id=s.owner_id JOIN class_members cm ON cm.class_id=tc.class_id JOIN accounts d ON d.owner_id=cm.user_id JOIN school_classes c ON c.id=tc.class_id JOIN school_years y ON y.id=c.year_id WHERE s.id=NEW.source AND d.id=NEW.destination AND d.kind='personal' AND y.school_id=NEW.school_id) THEN RAISE(ABORT,'student not assigned to teacher') END;
END;
