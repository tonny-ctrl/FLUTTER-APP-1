<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

$user = require_authenticated_user($con);
$tokenHash = hash('sha256', bearer_token());

try {
    $statement = $con->prepare(
        'DELETE FROM api_tokens WHERE token_hash = ? AND user_id = ?'
    );
    $statement->bind_param('si', $tokenHash, $user['id']);
    $statement->execute();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Logout could not be completed.',
    ]);
}

send_json(200, ['success' => true]);
