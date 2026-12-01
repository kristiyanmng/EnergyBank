CREATE TABLE school_years(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),name TEXT NOT NULL,UNIQUE(school_id,name));
CREATE TABLE school_classes(id TEXT PRIMARY KEY,year_id TEXT NOT NULL REFERENCES school_years(id),name TEXT NOT NULL,UNIQUE(year_id,name));
CREATE TABLE class_members(class_id TEXT NOT NULL REFERENCES school_classes(id),user_id TEXT NOT NULL REFERENCES users(id),PRIMARY KEY(class_id,user_id));
CREATE TABLE rewards(transfer_id TEXT PRIMARY KEY REFERENCES transfers(id),school_id TEXT NOT NULL REFERENCES schools(id),student_id TEXT NOT NULL REFERENCES users(id),title TEXT NOT NULL);
CREATE TABLE notification_reads(user_id TEXT NOT NULL REFERENCES users(id),transfer_id TEXT NOT NULL REFERENCES transfers(id),PRIMARY KEY(user_id,transfer_id));
