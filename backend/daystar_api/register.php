<?php
require_once __DIR__ . '/connect.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_json(405, ['success' => false, 'message' => 'POST is required.']);
}

$data = read_json_body();
$username = $data['username'] ?? null;
$email = $data['email'] ?? null;
$password = $data['password'] ?? null;

if (!is_string($username) || !is_string($email) || !is_string($password)) {
    send_json(400, ['success' => false, 'message' => 'All fields are required.']);
}

$username = trim($username);
$email = trim($email);

if ($username === '' || strlen($username) > 80) {
    send_json(400, [
        'success' => false,
        'message' => 'Username is required and must be 80 characters or fewer.',
    ]);
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 255) {
    send_json(400, ['success' => false, 'message' => 'Enter a valid email address.']);
}
if (strlen($password) < 8) {
    send_json(400, [
        'success' => false,
        'message' => 'Password must be at least 8 characters.',
    ]);
}

try {
    $statement = $con->prepare(
        'INSERT INTO users (username, email, password_hash)
         VALUES (?, ?, ?)'
    );
    $passwordHash = password_hash($password, PASSWORD_DEFAULT);
    $statement->bind_param('sss', $username, $email, $passwordHash);
    $statement->execute();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    if ($error->getCode() === 1062) {
        send_json(409, [
            'success' => false,
            'message' => 'That username or email is already registered.',
        ]);
    }
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Registration could not be completed.',
    ]);
}

send_json(201, ['success' => true, 'message' => 'Account created.']);
