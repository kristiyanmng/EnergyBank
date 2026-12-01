CREATE TABLE store_products(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),name TEXT NOT NULL,category TEXT NOT NULL,price INTEGER NOT NULL CHECK(price BETWEEN 1 AND 1000000),stock INTEGER NOT NULL CHECK(stock>=0),active INTEGER NOT NULL DEFAULT 1 CHECK(active IN(0,1)));
CREATE TABLE store_orders(id TEXT PRIMARY KEY,school_id TEXT NOT NULL REFERENCES schools(id),buyer_id TEXT NOT NULL REFERENCES users(id),product_id TEXT NOT NULL REFERENCES store_products(id),product_name TEXT NOT NULL,quantity INTEGER NOT NULL CHECK(quantity BETWEEN 1 AND 100),unit_price INTEGER NOT NULL CHECK(unit_price>0),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER store_order_validate BEFORE INSERT ON store_orders BEGIN
 SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM store_products WHERE id=NEW.product_id AND school_id=NEW.school_id AND active=1 AND stock>=NEW.quantity AND price=NEW.unit_price) THEN RAISE(ABORT,'stock or price changed') END;
END;
CREATE TRIGGER store_order_stock AFTER INSERT ON store_orders BEGIN
 UPDATE store_products SET stock=stock-NEW.quantity WHERE id=NEW.product_id;
END;
