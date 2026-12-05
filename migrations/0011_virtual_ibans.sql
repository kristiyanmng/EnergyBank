CREATE TABLE virtual_ibans(seq INTEGER PRIMARY KEY AUTOINCREMENT,account_id TEXT NOT NULL UNIQUE REFERENCES accounts(id));
INSERT INTO virtual_ibans(account_id) SELECT id FROM accounts WHERE kind='personal' ORDER BY id;
CREATE TRIGGER virtual_iban_create AFTER INSERT ON accounts WHEN NEW.kind='personal' BEGIN INSERT INTO virtual_ibans(account_id) VALUES(NEW.id); END;
