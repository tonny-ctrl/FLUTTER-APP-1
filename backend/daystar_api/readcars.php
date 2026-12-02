<?php
require_once __DIR__ . '/connect.php';
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$flag = ['success' => 0, 'data' => []];

try {
    $result = $con->query(
        'SELECT id, category_id, name, image, model_year, price, mileage,
                fuel_type, transmission, location, status, is_featured
         FROM cars
         ORDER BY id'
    );
    while ($row = $result->fetch_assoc()) {
        $flag['data'][] = $row;
    }
    $flag['success'] = 1;
    echo json_encode($flag);
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => 0,
        'data' => [],
        'message' => 'Could not load cars.',
    ]);
}
