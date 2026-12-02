<?php
require_once __DIR__ . '/connect.php';

try {
    $con->query('SELECT 1');
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Database query failed. Check the carsale_db database.',
    ]);
}

send_json(200, ['success' => true, 'database' => 'connected']);
