CREATE TABLE product_files(id TEXT PRIMARY KEY,product_id TEXT NOT NULL REFERENCES store_products(id),school_id TEXT NOT NULL REFERENCES schools(id),filename TEXT NOT NULL,size INTEGER NOT NULL CHECK(size>0),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX product_files_product ON product_files(product_id);
