<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_json(405, ['success' => false, 'message' => 'POST is required.']);
}

$user = require_authenticated_user($con);
$data = read_json_body();
$carId = filter_var(
    $data['car_id'] ?? null,
    FILTER_VALIDATE_INT,
    ['options' => ['min_range' => 1]]
);

if ($carId === false) {
    send_json(400, [
        'success' => false,
        'message' => 'A valid car ID is required.',
    ]);
}

$userId = (int) $user['id'];
$inTransaction = false;

try {
    $con->begin_transaction();
    $inTransaction = true;

    $statement = $con->prepare(
        'SELECT name, model_year, price, status
         FROM cars
         WHERE id = ?
         FOR UPDATE'
    );
    $statement->bind_param('i', $carId);
    $statement->execute();
    $statement->bind_result($carName, $modelYear, $price, $carStatus);
    $found = $statement->fetch();
    $statement->close();

    if (!$found) {
        $con->rollback();
        $inTransaction = false;
        send_json(404, [
            'success' => false,
            'message' => 'That car could not be found.',
        ]);
    }

    if ($carStatus !== 'available') {
        $con->rollback();
        $inTransaction = false;
        send_json(409, [
            'success' => false,
            'message' => 'This car is no longer available to reserve.',
        ]);
    }

    $orderNumber = 'DS-' . gmdate('Ymd') . '-' . strtoupper(bin2hex(random_bytes(4)));
    $statement = $con->prepare(
        "INSERT INTO orders (order_number, user_id, car_id, total_amount, status)
         VALUES (?, ?, ?, ?, 'processing')"
    );
    $statement->bind_param('siis', $orderNumber, $userId, $carId, $price);
    $statement->execute();
    $statement->close();

    $statement = $con->prepare(
        "UPDATE cars SET status = 'reserved'
         WHERE id = ? AND status = 'available'"
    );
    $statement->bind_param('i', $carId);
    $statement->execute();
    $updated = $statement->affected_rows === 1;
    $statement->close();

    if (!$updated) {
        $con->rollback();
        $inTransaction = false;
        send_json(409, [
            'success' => false,
            'message' => 'This car is no longer available to reserve.',
        ]);
    }

    $activityTitle = 'Reservation placed: ' . $carName . ' ' . $modelYear;
    $statement = $con->prepare(
        "INSERT INTO activities (user_id, title, activity_type)
         VALUES (?, ?, 'order')"
    );
    $statement->bind_param('is', $userId, $activityTitle);
    $statement->execute();
    $statement->close();

    $con->commit();
    $inTransaction = false;
} catch (mysqli_sql_exception $error) {
    if ($inTransaction) {
        $con->rollback();
    }
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'The reservation could not be completed.',
    ]);
}

send_json(201, [
    'success' => true,
    'data' => [
        'order_number' => $orderNumber,
        'car_id' => (int) $carId,
        'car_name' => $carName,
        'model_year' => (int) $modelYear,
        'total_amount' => $price,
        'order_status' => 'processing',
        'car_status' => 'reserved',
    ],
]);
