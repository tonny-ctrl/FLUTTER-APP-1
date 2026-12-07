-- Photo-only vehicles use estimated model years and Kenyan-market prices.
-- Confirm these estimates against each vehicle's registration before real sale.
START TRANSACTION;

UPDATE cars AS existing
JOIN categories AS category
  ON category.name = CASE existing.name
      WHEN 'Lexus RX 350' THEN 'Luxury Cars'
      WHEN 'Toyota Prado TX' THEN 'Luxury Cars'
      WHEN 'BMW X5' THEN 'Luxury Cars'
      WHEN 'Mercedes-Benz C-Class' THEN 'Luxury Cars'
      WHEN 'Honda Fit' THEN 'Tuned Cars'
  END
SET existing.category_id = category.id
WHERE existing.name IN (
    'Lexus RX 350',
    'Toyota Prado TX',
    'BMW X5',
    'Mercedes-Benz C-Class',
    'Honda Fit'
);

INSERT INTO cars (
    category_id,
    name,
    image,
    model_year,
    price,
    mileage,
    fuel_type,
    transmission,
    location,
    status,
    is_featured
)
SELECT category.id,
       inventory.name,
       inventory.image,
       inventory.model_year,
       inventory.price,
       0,
       NULL,
       NULL,
       NULL,
       'available',
       0
FROM (
    SELECT 'Racing car' AS category_name,
           'Mercedes-AMG GT3' AS name,
           'AMG G GT3.jpg' AS image,
           2022 AS model_year,
           65000000.00 AS price
    UNION ALL SELECT 'Racing Bikes', 'BMW S 1000 RR', 'BMW bike.jpg', 2021, 2800000.00
    UNION ALL SELECT 'Classic and vintage', 'BMW M3 E30', 'BMW vintage.jpg', 1990, 8500000.00
    UNION ALL SELECT 'Luxury Cars', 'Cadillac Escalade', 'Cadillac.jpg', 2021, 18000000.00
    UNION ALL SELECT 'Muscle Cars', 'Chevrolet Camaro SS', 'Camaro SS.jpg', 2018, 8000000.00
    UNION ALL SELECT 'Muscle Cars', 'Dodge Challenger', 'Dodge Challenger.jpg', 2019, 9000000.00
    UNION ALL SELECT 'Classic and vintage', 'Ferrari 348', 'Ferrari 348 .jpg', 1993, 13000000.00
    UNION ALL SELECT 'Racing Bikes', 'Ferrari-style Sport Bike', 'Ferrari bike.jpg', 2024, 2500000.00
    UNION ALL SELECT 'Muscle Cars', 'Ford Mustang GT', 'Ford mustang.jpg', 1967, 8500000.00
    UNION ALL SELECT 'Trucks', 'Ford F-150 Raptor', 'Ford Rapture.jpg', 2022, 17000000.00
    UNION ALL SELECT 'Classic and vintage', 'Ford Mustang Fastback', 'Ford.jpg', 1967, 8000000.00
    UNION ALL SELECT 'Luxury Cars', 'Mercedes-Benz G-Class', 'G Class.jpg', 2021, 21000000.00
    UNION ALL SELECT 'Racing Bikes', 'Honda Sport Motorcycle', 'Honda  Motorbike.jpg', 2021, 900000.00
    UNION ALL SELECT 'Tuned Cars', 'Honda Civic Tuned', 'Honda Civic Tuned.jpg', 2018, 3200000.00
    UNION ALL SELECT 'Trucks', 'Isuzu D-Max', 'ISUZU DMAX.jpg', 2021, 3500000.00
    UNION ALL SELECT 'Luxury Cars', 'Lexus SUV', 'Lexus RM.jpg', 2021, 13000000.00
    UNION ALL SELECT 'Luxury Cars', 'Mercedes-Maybach S-Class', 'Maybach.jpg', 2021, 38000000.00
    UNION ALL SELECT 'Luxury Cars', 'Mercedes-Maybach GLS 600', 'Mercedes Benz GLS 600 Maybach 2024.jpg', 2024, 55000000.00
    UNION ALL SELECT 'Racing car', 'Nissan GT-R', 'Nissan GT-R .jpg', 2017, 22000000.00
    UNION ALL SELECT 'Tuned Cars', 'Nissan 350Z Tuned', 'Nissan GTR Tuned.jpg', 2006, 4500000.00
    UNION ALL SELECT 'Tuned Cars', 'Peugeot 406 Tuned', 'Peugeot 406 sedan Tuned.jpg', 2004, 1200000.00
    UNION ALL SELECT 'Racing car', 'Porsche 911', 'porsche 911.jpg', 2018, 25990000.00
    UNION ALL SELECT 'Tuned Cars', 'Nissan 350Z Drift Build', 'Racer 1.jpg', 2007, 4800000.00
    UNION ALL SELECT 'Trucks', 'RAM 1500', 'RAM Truck.jpg', 2021, 14500000.00
    UNION ALL SELECT 'Racing Bikes', 'Suzuki GSX-R', 'SUZUKI bike.jpg', 2020, 1800000.00
    UNION ALL SELECT 'Tuned Cars', 'Suzuki Swift Tuned', 'Suzuki Swift Tuned.jpg', 2019, 1500000.00
    UNION ALL SELECT 'Trucks', 'Toyota Hilux', 'Toyota Hilux.jpg', 2021, 5900000.00
    UNION ALL SELECT 'Racing Bikes', 'Triumph Bonneville T120', 'TRIUMPH T120.jpg', 2024, 1430000.00
    UNION ALL SELECT 'Classic and vintage', 'Cadillac Coupe DeVille', 'vintage 66.jpg', 1958, 6000000.00
) AS inventory
JOIN categories AS category
  ON category.name = inventory.category_name
LEFT JOIN cars AS existing
  ON existing.image = inventory.image
WHERE existing.id IS NULL;

COMMIT;
