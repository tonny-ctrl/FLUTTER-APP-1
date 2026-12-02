<?php
header('Content-Type: application/json; charset=utf-8');
// This open CORS policy is for local development only.
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function send_json(int $status, array $data): void
{
    http_response_code($status);
    echo json_encode($data);
    exit;
}

function read_json_body(): array
{
    $data = json_decode(file_get_contents('php://input'), true);
    if (!is_array($data)) {
        send_json(400, ['success' => false, 'message' => 'Invalid JSON request.']);
    }
    return $data;
}
