<?php

declare(strict_types=1);

require_once __DIR__ . '/../../config/connexion.php';
require_once __DIR__ . '/../../config/api.php';

requireMethod('POST');

$input = getJsonBody();
$email = trim((string)($input['email'] ?? ''));
$password = (string)($input['mot_de_passe'] ?? '');

if ($email === '' || $password === '') {
    jsonResponse(400, ['error' => 'L\'adresse e-mail et le mot de passe sont obligatoires']);
}

$pdo = getDbConnection();
$stmt = $pdo->prepare(
    'SELECT idBenevole, nom, prenom, email, profil_acces, mdp, date_depart
     FROM benevole
     WHERE LOWER(email) = LOWER(:email)
     LIMIT 1'
);
$stmt->execute(['email' => $email]);
$user = $stmt->fetch();

if (!$user || !password_verify($password, (string)$user['mdp'])) {
    jsonResponse(401, ['error' => 'Identifiants invalides']);
}

if ($user['date_depart'] !== null) {
    jsonResponse(403, ['error' => 'Ce compte bénévole n\'est plus actif']);
}

session_regenerate_id(true);

$sessionUser = [
    'id_benevole' => (int)$user['id_benevole'],
    'nom' => $user['nom'],
    'prenom' => $user['prenom'],
    'email' => $user['email'],
    'profil_acces' => $user['profil_acces'],
];

$_SESSION['user'] = $sessionUser;

jsonResponse(200, [
    'message' => 'Connexion réussie',
    'user' => $sessionUser,
]);