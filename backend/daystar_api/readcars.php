<?php
require_once __DIR__ . '/connect.php';
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$flag = ['success' => 0, 'data' => []];
$categoryId = null;

if (isset($_GET['category_id'])) {
    $categoryId = filter_var($_GET['category_id'], FILTER_VALIDATE_INT);
    if ($categoryId === false || $categoryId < 1) {
        http_response_code(400);
        echo json_encode([
            'success' => 0,
            'data' => [],
            'message' => 'Invalid category ID.',
        ]);
        exit;
    }
}

try {
    $query = 'SELECT id, category_id, name, image, model_year, price, mileage,
                     fuel_type, transmission, location, status, is_featured
              FROM cars';
    if ($categoryId === null) {
        $result = $con->query("$query ORDER BY id");
    } else {
        $statement = $con->prepare("$query WHERE category_id = ? ORDER BY id");
        $statement->bind_param('i', $categoryId);
        $statement->execute();
        $result = $statement->get_result();
    }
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
