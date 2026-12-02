<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

require_authenticated_user($con);
$data = [];

try {
    $result = $con->query(
        'SELECT categories.id, categories.name, categories.icon,
                COUNT(cars.id) AS car_count
         FROM categories
         LEFT JOIN cars ON cars.category_id = categories.id
         GROUP BY categories.id, categories.name, categories.icon
         ORDER BY categories.name'
    );
    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'data' => [],
        'message' => 'Could not load categories.',
    ]);
}

send_json(200, ['success' => true, 'data' => $data]);
