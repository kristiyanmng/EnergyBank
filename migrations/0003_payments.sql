CREATE TABLE card_payments(transfer_id TEXT PRIMARY KEY,card_id TEXT NOT NULL REFERENCES cards(id),amount INTEGER NOT NULL CHECK(amount>0),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER card_payment_validate BEFORE INSERT ON card_payments BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM cards WHERE id=NEW.card_id AND status='active' AND daily_limit>=NEW.amount+COALESCE((SELECT SUM(amount) FROM card_payments WHERE card_id=NEW.card_id AND date(created_at)=date('now')),0)) THEN RAISE(ABORT,'card blocked or limit exceeded') END;
END;
