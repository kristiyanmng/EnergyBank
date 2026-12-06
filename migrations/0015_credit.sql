CREATE TABLE credit_loans(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),borrower TEXT NOT NULL REFERENCES users(id),principal INTEGER NOT NULL CHECK(principal BETWEEN 10 AND 500),weeks INTEGER NOT NULL CHECK(weeks BETWEEN 2 AND 12),interest INTEGER NOT NULL CHECK(interest>=0),paid INTEGER NOT NULL DEFAULT 0 CHECK(paid>=0 AND paid<=principal+interest),status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN('pending','active','rejected','paid')),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,approved_at TEXT,approved_by TEXT REFERENCES users(id));
CREATE UNIQUE INDEX credit_one_open ON credit_loans(borrower) WHERE status IN('pending','active');
CREATE TABLE credit_payments(id TEXT PRIMARY KEY,loan_id TEXT NOT NULL REFERENCES credit_loans(id),amount INTEGER NOT NULL CHECK(amount>0),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER credit_disburse AFTER UPDATE OF status ON credit_loans WHEN OLD.status='pending' AND NEW.status='active' BEGIN
 INSERT INTO transfers(id,school_id,source,destination,amount,actor,reason) VALUES(NEW.id,NEW.school_id,(SELECT id FROM accounts WHERE school_id=NEW.school_id AND kind='reserve'),(SELECT id FROM accounts WHERE owner_id=NEW.borrower AND school_id=NEW.school_id AND kind='personal'),NEW.principal,NEW.approved_by,'Учебен кредит');
END;
CREATE TRIGGER credit_payment_validate BEFORE INSERT ON credit_payments BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM credit_loans WHERE id=NEW.loan_id AND status='active' AND principal+interest-paid>=NEW.amount) THEN RAISE(ABORT,'invalid credit payment') END;
END;
CREATE TRIGGER credit_payment_apply AFTER INSERT ON credit_payments BEGIN
 INSERT INTO transfers(id,school_id,source,destination,amount,actor,reason) SELECT NEW.id,l.school_id,(SELECT id FROM accounts WHERE owner_id=l.borrower AND school_id=l.school_id AND kind='personal'),(SELECT id FROM accounts WHERE school_id=l.school_id AND kind='reserve'),NEW.amount,l.borrower,'Погасяване на учебен кредит' FROM credit_loans l WHERE l.id=NEW.loan_id;
 UPDATE credit_loans SET paid=paid+NEW.amount,status=CASE WHEN paid+NEW.amount=principal+interest THEN 'paid' ELSE 'active' END WHERE id=NEW.loan_id;
END;
