INSERT INTO categories (name, icon)
VALUES
    ('Racing Bikes', 'two_wheeler'),
    ('Tuned Cars', 'sports_motorsports'),
    ('Luxury Cars', 'star'),
    ('Racing car', 'sports_motorsports'),
    ('Classic and vintage', 'time_to_leave'),
    ('Muscle Cars', 'directions_car_filled'),
    ('Trucks', 'local_shipping')
ON DUPLICATE KEY UPDATE icon = VALUES(icon);
