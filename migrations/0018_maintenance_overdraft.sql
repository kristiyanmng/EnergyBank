ALTER TABLE account_maintenance ADD COLUMN overdraft INTEGER NOT NULL DEFAULT 0 CHECK(overdraft>=0);
DROP TRIGGER transfer_validate;
DROP TRIGGER transfer_apply;
CREATE TRIGGER transfer_validate BEFORE INSERT ON transfers BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM accounts WHERE id=NEW.source AND school_id=NEW.school_id AND (balance>=NEW.amount OR (kind='personal' AND NEW.amount=5 AND NEW.id LIKE 'maintenance:%' AND EXISTS(SELECT 1 FROM maintenance_charges c WHERE c.account_id=NEW.source AND NEW.id='maintenance:'||c.account_id||':'||c.period) AND EXISTS(SELECT 1 FROM accounts r WHERE r.id=NEW.destination AND r.kind='reserve' AND r.school_id=NEW.school_id)))) OR NOT EXISTS(SELECT 1 FROM accounts WHERE id=NEW.destination AND school_id=NEW.school_id) THEN RAISE(ABORT,'invalid transfer') END;
END;
CREATE TRIGGER transfer_apply AFTER INSERT ON transfers BEGIN
 UPDATE account_maintenance SET overdraft=overdraft+max(0,NEW.amount-(SELECT balance FROM accounts WHERE id=NEW.source)) WHERE account_id=NEW.source AND NEW.id LIKE 'maintenance:%';
 UPDATE accounts SET balance=max(0,balance-NEW.amount) WHERE id=NEW.source;
 UPDATE accounts SET balance=balance+NEW.amount WHERE id=NEW.destination;
END;
CREATE TRIGGER maintenance_offset_incoming AFTER UPDATE OF balance ON accounts WHEN NEW.kind='personal' AND NEW.balance>0 AND EXISTS(SELECT 1 FROM account_maintenance WHERE account_id=NEW.id AND overdraft>0) BEGIN
 UPDATE accounts SET balance=max(0,NEW.balance-(SELECT overdraft FROM account_maintenance WHERE account_id=NEW.id)) WHERE id=NEW.id;
 UPDATE account_maintenance SET overdraft=max(0,overdraft-NEW.balance) WHERE account_id=NEW.id;
END;
