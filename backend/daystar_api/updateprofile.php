<?php
require_once __DIR__ . '/connect.php';
require_once __DIR__ . '/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_json(405, ['success' => false, 'message' => 'POST is required.']);
}

$user = require_authenticated_user($con);
$data = read_json_body();
$username = $data['username'] ?? null;
$email = $data['email'] ?? null;
$phone = $data['phone'] ?? null;
$address = $data['address'] ?? null;

if (!is_string($username) || !is_string($email) ||
    !is_string($phone) || !is_string($address)) {
    send_json(400, ['success' => false, 'message' => 'Invalid profile data.']);
}

$username = trim($username);
$email = trim($email);
$phone = trim($phone);
$address = trim($address);

if ($username === '' || strlen($username) > 80) {
    send_json(400, [
        'success' => false,
        'message' => 'Username is required and must be 80 characters or fewer.',
    ]);
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 255) {
    send_json(400, ['success' => false, 'message' => 'Enter a valid email address.']);
}
if (strlen($phone) > 50 || strlen($address) > 255) {
    send_json(400, [
        'success' => false,
        'message' => 'Phone or address is too long.',
    ]);
}

try {
    $statement = $con->prepare(
        'UPDATE users
         SET username = ?, email = ?, phone = ?, address = ?
         WHERE id = ?'
    );
    $statement->bind_param(
        'ssssi',
        $username,
        $email,
        $phone,
        $address,
        $user['id']
    );
    $statement->execute();
    $statement->close();
} catch (mysqli_sql_exception $error) {
    if ($error->getCode() === 1062) {
        send_json(409, [
            'success' => false,
            'message' => 'That username or email is already in use.',
        ]);
    }
    error_log($error->getMessage());
    send_json(500, [
        'success' => false,
        'message' => 'Your profile could not be updated.',
    ]);
}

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
        'message' => 'Profile updated but could not be loaded.',
    ]);
}

send_json(200, ['success' => true, 'data' => $profile]);
