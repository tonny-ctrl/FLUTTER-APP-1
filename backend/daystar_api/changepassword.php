<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_json(405, ['success' => false, 'message' => 'POST is required.']);
}

$user = require_authenticated_user($con);
$data = read_json_body();
$currentPassword = $data['current_password'] ?? null;
$newPassword = $data['new_password'] ?? null;

if (!is_string($currentPassword) || !is_string($newPassword)) {
    send_json(400, ['success' => false, 'message' => 'Both passwords are required.']);
}
if (strlen($newPassword) < 8) {
    send_json(400, [
        'success' => false,
        'message' => 'New password must be at least 8 characters.',
    ]);
}
if ($currentPassword === $newPassword) {
    send_json(400, [
        'success' => false,
        'message' => 'New password must be different from your current password.',
    ]);
}

try {
    $statement = $con->prepare('SELECT password_hash FROM users WHERE id = ? LIMIT 1');
    $statement->bind_param('i', $user['id']);
    $statement->execute();
    $statement->bind_result($passwordHash);
    $found = $statement->fetch();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, ['success' => false, 'message' => 'Password could not be changed.']);
}

if (!$found || !password_verify($currentPassword, $passwordHash)) {
    send_json(401, [
        'success' => false,
        'message' => 'Your current password is incorrect.',
    ]);
}

$newPasswordHash = password_hash($newPassword, PASSWORD_DEFAULT);

try {
    $statement = $con->prepare('UPDATE users SET password_hash = ? WHERE id = ?');
    $statement->bind_param('si', $newPasswordHash, $user['id']);
    $statement->execute();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, ['success' => false, 'message' => 'Password could not be changed.']);
}

send_json(200, [
    'success' => true,
    'message' => 'Password changed successfully.',
]);
