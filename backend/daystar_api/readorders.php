<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

$user = require_authenticated_user($con);
$data = [];

try {
    $statement = $con->prepare(
        'SELECT o.order_number, o.order_date, o.total_amount, o.status,
                c.name AS car_name, c.model_year, c.image
         FROM orders o
         JOIN cars c ON c.id = o.car_id
         WHERE o.user_id = ?
         ORDER BY o.order_date DESC'
    );
    $statement->bind_param('i', $user['id']);
    $statement->execute();
    $result = $statement->get_result();
    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'data' => [],
        'message' => 'Could not load your orders.',
    ]);
}

send_json(200, ['success' => true, 'data' => $data]);
