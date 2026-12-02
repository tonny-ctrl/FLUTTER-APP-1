<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

require_authenticated_user($con);

try {
    $result = $con->query(
        "SELECT
            (SELECT COUNT(*) FROM cars) AS cars_listed,
            (SELECT COUNT(*) FROM cars WHERE status = 'sold') AS sold_count,
            (SELECT COUNT(*) FROM orders WHERE status = 'processing') AS pending_count,
            (SELECT COALESCE(SUM(total_amount), 0)
             FROM orders WHERE status = 'delivered') AS revenue"
    );
    $stats = $result->fetch_assoc();

    $featuredResult = $con->query(
        'SELECT id, name, model_year, price, mileage, image
         FROM cars
         WHERE is_featured = 1
         ORDER BY id DESC
         LIMIT 6'
    );
    $featured = [];
    while ($row = $featuredResult->fetch_assoc()) {
        $featured[] = $row;
    }

    $activityResult = $con->query(
        'SELECT title, activity_type, created_at
         FROM activities
         ORDER BY created_at DESC
         LIMIT 10'
    );
    $activities = [];
    while ($row = $activityResult->fetch_assoc()) {
        $activities[] = $row;
    }
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Could not load the dashboard.',
    ]);
}

send_json(200, [
    'success' => true,
    'data' => [
        'stats' => $stats,
        'featured_cars' => $featured,
        'activities' => $activities,
    ],
]);
