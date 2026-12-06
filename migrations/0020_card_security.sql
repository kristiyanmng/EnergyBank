ALTER TABLE cards ADD COLUMN expires_on TEXT;
ALTER TABLE cards ADD COLUMN cvv TEXT;
ALTER TABLE cards ADD COLUMN pin_salt TEXT;
ALTER TABLE cards ADD COLUMN pin_hash TEXT;
ALTER TABLE cards ADD COLUMN monthly_limit INTEGER NOT NULL DEFAULT 5000 CHECK(monthly_limit BETWEEN 0 AND 1000000);
UPDATE cards SET expires_on=date('now','start of month','+37 months','-1 day'),cvv=printf('%03d',abs(random()%1000));
CREATE TRIGGER card_security_init AFTER INSERT ON cards BEGIN
 UPDATE cards SET expires_on=date('now','start of month','+37 months','-1 day'),cvv=printf('%03d',abs(random()%1000)) WHERE id=NEW.id;
END;
CREATE TRIGGER card_monthly_validate BEFORE INSERT ON card_payments BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM cards WHERE id=NEW.card_id AND expires_on>=date('now') AND pin_hash IS NOT NULL AND monthly_limit>=NEW.amount+COALESCE((SELECT SUM(amount) FROM card_payments WHERE card_id=NEW.card_id AND strftime('%Y-%m',created_at)=strftime('%Y-%m','now')),0)) THEN RAISE(ABORT,'card expired or monthly limit exceeded') END;
END;
