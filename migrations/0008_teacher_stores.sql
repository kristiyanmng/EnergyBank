ALTER TABLE store_products ADD COLUMN owner_id TEXT REFERENCES users(id);
ALTER TABLE store_products ADD COLUMN single_purchase INTEGER NOT NULL DEFAULT 0 CHECK(single_purchase IN(0,1));
CREATE TABLE teacher_stores(owner_id TEXT PRIMARY KEY REFERENCES users(id),school_id TEXT NOT NULL REFERENCES schools(id),name TEXT NOT NULL);
CREATE INDEX store_order_buyer_product ON store_orders(buyer_id,product_id);
CREATE TRIGGER store_single_purchase BEFORE INSERT ON store_orders WHEN EXISTS(SELECT 1 FROM store_products WHERE id=NEW.product_id AND single_purchase=1) BEGIN
 SELECT CASE WHEN NEW.quantity<>1 OR EXISTS(SELECT 1 FROM store_orders WHERE buyer_id=NEW.buyer_id AND product_id=NEW.product_id) THEN RAISE(ABORT,'single purchase only') END;
END;
