CREATE TABLE virtual_card_numbers(seq INTEGER PRIMARY KEY AUTOINCREMENT CHECK(seq BETWEEN 1 AND 999999999999),card_id TEXT NOT NULL UNIQUE REFERENCES cards(id));
INSERT INTO virtual_card_numbers(card_id) SELECT id FROM cards ORDER BY id;
CREATE TRIGGER virtual_card_number_create AFTER INSERT ON cards BEGIN INSERT INTO virtual_card_numbers(card_id) VALUES(NEW.id); END;
CREATE TRIGGER card_design_immutable BEFORE UPDATE OF design ON cards WHEN NEW.design<>OLD.design BEGIN SELECT RAISE(ABORT,'card design is permanent'); END;
