<?php

function bearer_token(): string
{
    $authorization = $_SERVER['HTTP_AUTHORIZATION']
        ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
        ?? '';

    if ($authorization === '' && function_exists('getallheaders')) {
        foreach (getallheaders() as $name => $value) {
            if (strcasecmp($name, 'Authorization') === 0) {
                $authorization = $value;
                break;
            }
        }
    }

    if (!preg_match('/^Bearer\s+([a-f0-9]{64})$/i', $authorization, $matches)) {
        send_json(401, [
            'success' => false,
            'message' => 'Please log in to continue.',
        ]);
    }

    return $matches[1];
}

function require_authenticated_user(mysqli $con): array
{
    $tokenHash = hash('sha256', bearer_token());
    try {
        $statement = $con->prepare(
            'SELECT u.id, u.username, u.email, u.phone, u.address, u.role,
                    u.created_at
             FROM api_tokens t
             JOIN users u ON u.id = t.user_id
             WHERE t.token_hash = ? AND t.expires_at > UTC_TIMESTAMP()
             LIMIT 1'
        );
        $statement->bind_param('s', $tokenHash);
        $statement->execute();
        $statement->bind_result(
            $userId,
            $username,
            $email,
            $phone,
            $address,
            $role,
            $createdAt
        );
        $found = $statement->fetch();
        $statement->close();
    } catch (mysqli_sql_exception $error) {
        error_log($error->getMessage());
        send_json(500, [
            'success' => false,
            'message' => 'Could not verify the login session.',
        ]);
    }

    if (!$found) {
        send_json(401, [
            'success' => false,
            'message' => 'Your login session has expired. Please log in again.',
        ]);
    }

    return [
        'id' => (int) $userId,
        'username' => $username,
        'email' => $email,
        'phone' => $phone,
        'address' => $address,
        'role' => $role,
        'created_at' => $createdAt,
    ];
}
