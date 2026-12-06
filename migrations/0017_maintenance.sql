CREATE TABLE account_maintenance(account_id TEXT PRIMARY KEY REFERENCES accounts(id),started_on TEXT NOT NULL DEFAULT (date('now')),months_charged INTEGER NOT NULL DEFAULT 0 CHECK(months_charged>=0));
INSERT INTO account_maintenance(account_id) SELECT id FROM accounts WHERE kind='personal';
CREATE TRIGGER account_maintenance_create AFTER INSERT ON accounts WHEN NEW.kind='personal' BEGIN
 INSERT INTO account_maintenance(account_id) VALUES(NEW.id);
END;
CREATE TABLE maintenance_charges(account_id TEXT NOT NULL REFERENCES account_maintenance(account_id),period INTEGER NOT NULL CHECK(period>0),posted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(account_id,period));
CREATE TRIGGER maintenance_charge_validate BEFORE INSERT ON maintenance_charges BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM account_maintenance m WHERE m.account_id=NEW.account_id AND NEW.period=m.months_charged+1 AND date('now')>=date(m.started_on,'start of month','+'||NEW.period||' months','+'||(min(CAST(strftime('%d',m.started_on) AS INTEGER),CAST(strftime('%d',date(m.started_on,'start of month','+'||(NEW.period+1)||' months','-1 day')) AS INTEGER))-1)||' days')) THEN RAISE(ABORT,'invalid maintenance period') END;
END;
CREATE TRIGGER maintenance_charge_apply AFTER INSERT ON maintenance_charges BEGIN
 INSERT INTO transfers(id,school_id,source,destination,amount,actor,reason)
 SELECT 'maintenance:'||a.id||':'||NEW.period,a.school_id,a.id,r.id,5,a.owner_id,'Месечна такса за обслужване' FROM accounts a JOIN accounts r ON r.school_id=a.school_id AND r.kind='reserve' WHERE a.id=NEW.account_id AND a.kind='personal';
 UPDATE account_maintenance SET months_charged=NEW.period WHERE account_id=NEW.account_id;
END;
