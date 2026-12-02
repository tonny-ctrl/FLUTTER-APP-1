INSERT INTO categories (name, icon)
VALUES
    ('SUVs', 'directions_car_filled'),
    ('Sedans', 'directions_car'),
    ('Hatchbacks', 'time_to_leave')
ON DUPLICATE KEY UPDATE icon = VALUES(icon);

UPDATE cars c
JOIN categories cat
  ON (cat.name = 'SUVs' AND c.name IN ('Lexus RX 350', 'Toyota Prado TX', 'BMW X5'))
  OR (cat.name = 'Sedans' AND c.name = 'Mercedes-Benz C-Class')
  OR (cat.name = 'Hatchbacks' AND c.name = 'Honda Fit')
SET c.category_id = cat.id
WHERE c.category_id IS NULL;
