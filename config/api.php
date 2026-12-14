<?php

declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function jsonResponse(int $statusCode, array $data): never
{
    http_response_code($statusCode);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

function getJsonBody(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return [];
    }

    $decoded = json_decode($raw, true);
    if (!is_array($decoded)) {
        jsonResponse(400, ['error' => 'Corps JSON invalide']);
    }

    return $decoded;
}

function requireMethod(string $method): void
{
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? '') !== strtoupper($method)) {
        jsonResponse(405, ['error' => 'Méthode non autorisée']);
    }
}

function requireAuth(): array
{
    if (empty($_SESSION['user'])) {
        jsonResponse(401, ['error' => 'Authentification requise']);
    }

    return $_SESSION['user'];
}

function requireRole(array $allowedRoles): array
{
    $user = requireAuth();
    $role = $user['profil_acces'] ?? '';

    if (!in_array($role, $allowedRoles, true)) {
        jsonResponse(403, ['error' => 'Accès refusé pour ce profil']);
    }

    return $user;
}