CREATE TABLE product_links(id TEXT PRIMARY KEY,product_id TEXT NOT NULL REFERENCES store_products(id),school_id TEXT NOT NULL REFERENCES schools(id),name TEXT NOT NULL,url TEXT NOT NULL);
CREATE INDEX product_links_product ON product_links(product_id);
