CREATE TABLE IF NOT EXISTS produits (
  id   SERIAL PRIMARY KEY,
  nom  TEXT NOT NULL,
  prix NUMERIC(8,2) NOT NULL
);
INSERT INTO produits (nom, prix) VALUES
  ('Clavier mécanique', 79.90),
  ('Souris sans fil',   29.90),
  ('Écran 27 pouces',  219.00);
