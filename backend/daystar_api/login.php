<?php
require_once __DIR__ . '/connect.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_json(405, ['success' => false, 'message' => 'POST is required.']);
}

$data = read_json_body();
$identifier = $data['identifier'] ?? null;
$password = $data['password'] ?? null;

if (!is_string($identifier) || !is_string($password) ||
    $identifier === '' || $password === '') {
    send_json(400, [
        'success' => false,
        'message' => 'Username/email and password are required.',
    ]);
}

try {
    $statement = $con->prepare(
        'SELECT id, username, email, password_hash, phone, address, role, created_at
         FROM users
         WHERE username = ? OR email = ?
         LIMIT 1'
    );
    $statement->bind_param('ss', $identifier, $identifier);
    $statement->execute();
    $statement->bind_result(
        $userId,
        $username,
        $email,
        $passwordHash,
        $phone,
        $address,
        $role,
        $createdAt
    );
    $found = $statement->fetch();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, ['success' => false, 'message' => 'Login could not be completed.']);
}

if (!$found || !password_verify($password, $passwordHash)) {
    send_json(401, [
        'success' => false,
        'message' => 'Invalid username/email or password.',
    ]);
}

$token = bin2hex(random_bytes(32));
$tokenHash = hash('sha256', $token);
$expiresAt = gmdate('Y-m-d H:i:s', time() + 30 * 24 * 60 * 60);
try {
    $statement = $con->prepare(
        'INSERT INTO api_tokens (user_id, token_hash, expires_at)
         VALUES (?, ?, ?)'
    );
    $statement->bind_param('iss', $userId, $tokenHash, $expiresAt);
    $statement->execute();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    send_json(500, ['success' => false, 'message' => 'Login could not be completed.']);
}

send_json(200, [
    'success' => true,
    'token' => $token,
    'user' => [
        'id' => (int) $userId,
        'username' => $username,
        'email' => $email,
        'phone' => $phone,
        'address' => $address,
        'role' => $role,
        'created_at' => $createdAt,
    ],
]);
