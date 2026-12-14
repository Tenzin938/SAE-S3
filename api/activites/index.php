<?php

declare(strict_types=1);

require_once __DIR__ . '/../../config/connexion.php';
require_once __DIR__ . '/../../config/api.php';

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? '');
$pdo = getDbConnection();

if ($method === 'GET') {
    requireAuth();

    $sql = 'SELECT * FROM activite';
    $params = [];

    if (!empty($_GET['statut'])) {
        $sql .= ' WHERE statut = :statut';
        $params['statut'] = trim((string)$_GET['statut']);
    }

    $sql .= ' ORDER BY date_debut ASC';

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $activites = $stmt->fetchAll();

    jsonResponse(200, [
        'count' => count($activites),
        'activites' => $activites,
    ]);
}

if ($method === 'POST') {
    requireRole(['administrateur', 'responsable_ateliers']);

    $input = getJsonBody();

    $intitule = trim((string)($input['intitule'] ?? ''));
    $dateDebut = trim((string)($input['date_debut'] ?? ''));
    $dateFin = trim((string)($input['date_fin'] ?? ''));
    $statut = trim((string)($input['statut'] ?? 'planifiée'));
    $idTypeActivite = $input['id_type_activite'] ?? null;
    $idLieu = $input['id_lieu'] ?? null;
    $inscriptionRequise = isset($input['inscription_requise']) ? (bool)$input['inscription_requise'] : true;

    if ($intitule === '' || $dateDebut === '' || $dateFin === '' || !$idTypeActivite || !$idLieu) {
        jsonResponse(400, [
            'error' => 'Champs obligatoires manquants (intitule, date_debut, date_fin, id_type_activite, id_lieu)',
        ]);
    }

    $stmt = $pdo->prepare(
        'INSERT INTO activite (
            intitule,
            description,
            date_debut,
            date_fin,
            capacite_max,
            nb_benevoles_requis,
            inscription_requise,
            frequentation_libre,
            statut,
            date_modification,
            id_type_activite,
            id_lieu
        ) VALUES (
            :intitule,
            :description,
            :date_debut,
            :date_fin,
            :capacite_max,
            :nb_benevoles_requis,
            :inscription_requise,
            :frequentation_libre,
            :statut,
            CURRENT_TIMESTAMP,
            :id_type_activite,
            :id_lieu
        )
        RETURNING *'
    );

    $stmt->execute([
        'intitule' => $intitule,
        'description' => $input['description'] ?? null,
        'date_debut' => $dateDebut,
        'date_fin' => $dateFin,
        'capacite_max' => $input['capacite_max'] ?? null,
        'nb_benevoles_requis' => $input['nb_benevoles_requis'] ?? null,
        'inscription_requise' => $inscriptionRequise,
        'frequentation_libre' => $input['frequentation_libre'] ?? null,
        'statut' => $statut,
        'id_type_activite' => (int)$idTypeActivite,
        'id_lieu' => (int)$idLieu,
    ]);

    $created = $stmt->fetch();

    jsonResponse(201, [
        'message' => 'Activité créée',
        'activite' => $created,
    ]);
}

jsonResponse(405, ['error' => 'Méthode non autorisée']);
