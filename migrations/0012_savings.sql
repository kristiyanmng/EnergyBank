CREATE TABLE savings_pockets(id TEXT PRIMARY KEY,account_id TEXT NOT NULL REFERENCES accounts(id),name TEXT NOT NULL,goal INTEGER NOT NULL CHECK(goal BETWEEN 0 AND 1000000000),balance INTEGER NOT NULL DEFAULT 0 CHECK(balance>=0),archived INTEGER NOT NULL DEFAULT 0 CHECK(archived IN(0,1)));
CREATE TABLE savings_moves(id TEXT PRIMARY KEY,pocket_id TEXT NOT NULL REFERENCES savings_pockets(id),direction TEXT NOT NULL CHECK(direction IN('deposit','withdraw')),amount INTEGER NOT NULL CHECK(amount>0),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER savings_validate BEFORE INSERT ON savings_moves BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM savings_pockets p JOIN accounts a ON a.id=p.account_id WHERE p.id=NEW.pocket_id AND p.archived=0 AND a.kind='personal' AND ((NEW.direction='deposit' AND a.balance>=NEW.amount) OR (NEW.direction='withdraw' AND p.balance>=NEW.amount))) THEN RAISE(ABORT,'invalid savings move') END;
END;
CREATE TRIGGER savings_apply AFTER INSERT ON savings_moves BEGIN
 UPDATE accounts SET balance=balance+CASE WHEN NEW.direction='deposit' THEN -NEW.amount ELSE NEW.amount END WHERE id=(SELECT account_id FROM savings_pockets WHERE id=NEW.pocket_id);
 UPDATE savings_pockets SET balance=balance+CASE WHEN NEW.direction='deposit' THEN NEW.amount ELSE -NEW.amount END WHERE id=NEW.pocket_id;
END;
