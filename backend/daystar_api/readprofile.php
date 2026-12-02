<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

$user = require_authenticated_user($con);

try {
    $statement = $con->prepare(
        'SELECT u.id, u.username, u.email, u.phone, u.address, u.role,
                u.created_at,
                (SELECT COUNT(*) FROM orders o WHERE o.user_id = u.id) AS order_count,
                (SELECT COUNT(*) FROM favorites f WHERE f.user_id = u.id) AS favorite_count
         FROM users u
         WHERE u.id = ?
         LIMIT 1'
    );
    $statement->bind_param('i', $user['id']);
    $statement->execute();
    $result = $statement->get_result();
    $profile = $result->fetch_assoc();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Could not load your profile.',
    ]);
}

if (!$profile) {
    send_json(404, [
        'success' => false,
        'message' => 'Profile not found.',
    ]);
}

send_json(200, ['success' => true, 'data' => $profile]);
