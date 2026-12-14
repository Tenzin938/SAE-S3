ROLLBACK; -- au cas où une transaction est restée ouverte après l'erreur

TRUNCATE TABLE
    posseder,
    intervenir,
    inscrire,
    suivre,
    exiger,
    sessionformation,
    activite,
    formation,
    competence,
    participant,
    lieu,
    typeactivite,
    benevole
    RESTART IDENTITY CASCADE;

-- 1. Bénévoles
INSERT INTO benevole (nom, prenom, email, numero_tel, date_arrivee, date_depart, profil_acces, mdp)
VALUES
    ('Martin', 'Claire', 'claire.martin@marfans-asso.fr', '06 12 34 56 78', '2022-03-15', NULL, 'administrateur', '$2y$12$DXhQ9TH5CZ9/BnLdXPsIIuHssNwmqHLMU7q0FItWKZSr3ikwbp8Z6'), --MDP : MartinClaire78
    ('Dupont', 'Lucas', 'lucas.dupont@marfans-asso.fr', '06 23 45 67 89', '2024-09-10', NULL, 'benevole', '$2y$12$3B8QgZbsGNQXlsA449aIUuPHrPbePrug5XrK7x0Nigc9ggqCPCA0O'), --MDP : DupontLucas89
    ('Bernard', 'Sophie', 'sophie.bernard@marfans-asso.fr', '06 34 56 78 90', '2021-11-02', NULL, 'responsable_ateliers', '$2y$12$cSTfbmP/8ngg232xuourIesy1/V5sOVGeNxBhZ3Ty06Udztd0pDnS'), --MDP : BernardSophie90
    ('Lefevre', 'Thomas', 'thomas.lefevre@marfans-asso.fr', '06 45 67 89 01', '2020-05-20', NULL, 'tresorier', '$2y$12$IVUI0rixpUIsdEa4T8oINONBsFclXETR.5upqHOIwyNZrEz27pkU.'), --MDP : LefevreThomas01
    ('Rousseau', 'Amélie', 'amelie.rousseau@marfans-asso.fr', '06 56 78 90 12', '2023-01-18', NULL, 'responsable_formations', '$2y$12$dK1xWcufUIK2MJ5bxPsQJuPoA2bPuJXkaNMGgIXGxWWCSHTTXzlf6'); --MDP : RousseauAmélie12

-- 2. Compétences
INSERT INTO competence (libelle)
VALUES
    ('Coordination partenariats'),
    ('Prise de parole publique'),
    ('Animation groupe'),
    ('Accueil familles'),
    ('Soutien administratif'),
    ('Écoute bienveillante'),
    ('Gestion logistique'),
    ('Éducation thérapeutique'),
    ('Comptabilité associative'),
    ('Bilans financeurs'),
    ('Ingénierie pédagogique');

-- 3. Association bénévole <-> compétence (via les e-mails et libellés pour éviter toute erreur d'ID)
INSERT INTO posseder (idBenevole, idCompetence)
SELECT b.idBenevole, c.idCompetence
FROM (
         VALUES
             ('claire.martin@marfans-asso.fr', 'Coordination partenariats'),
             ('claire.martin@marfans-asso.fr', 'Prise de parole publique'),
             ('claire.martin@marfans-asso.fr', 'Animation groupe'),
             ('lucas.dupont@marfans-asso.fr', 'Accueil familles'),
             ('lucas.dupont@marfans-asso.fr', 'Soutien administratif'),
             ('lucas.dupont@marfans-asso.fr', 'Écoute bienveillante'),
             ('sophie.bernard@marfans-asso.fr', 'Animation groupe'),
             ('sophie.bernard@marfans-asso.fr', 'Gestion logistique'),
             ('sophie.bernard@marfans-asso.fr', 'Éducation thérapeutique'),
             ('thomas.lefevre@marfans-asso.fr', 'Comptabilité associative'),
             ('thomas.lefevre@marfans-asso.fr', 'Bilans financeurs'),
             ('amelie.rousseau@marfans-asso.fr', 'Ingénierie pédagogique'),
             ('amelie.rousseau@marfans-asso.fr', 'Écoute bienveillante')
     ) AS lien(email, libelle)
         JOIN benevole b ON b.email = lien.email
         JOIN competence c ON c.libelle = lien.libelle;

-- 4. Lieux (IDs 1 à 4 dans cet ordre)
INSERT INTO lieu (nom, adresse)
VALUES
    ('Maison des Associations Paris 13', '11 rue Caillaux, 75013 Paris'),
    ('Hôpital Bichat - Espace Patients', '46 rue Henri Huchard, 75018 Paris'),
    ('Visioconférence (En ligne)', 'Lien sécurisé envoyé après inscription'),
    ('CHU Lyon - Salle Conférences', '59 boulevard Pinel, 69500 Bron');

-- 5. Formations (IDs 1 à 3 dans cet ordre)
INSERT INTO formation (intitule, description, obligatoire, duree_validite_mois)
VALUES
    ('Accueil des nouveaux adhérents et connaissance du syndrome de Marfan', 'Bases médicales vulgarisées, posture associative et confidentialité.', TRUE, NULL),
    ('Écoute active et animation de groupe de parole', 'Accompagner les patients et proches aidants dans un cadre bienveillant.', TRUE, 24),
    ('Premiers secours en santé mentale (PSSM)', 'Repérer et orienter une personne en situation de détresse.', FALSE, 36);

-- 6. Types d'activités (IDs 1 à 5 dans cet ordre)
INSERT INTO typeactivite (libelle, categorie)
VALUES
    ('Gestion du stress et quotidien', 'atelier'),
    ('Droits des patients et MDPH', 'conférence'),
    ('Parole entre patients et proches', 'groupe de parole'),
    ('Journée nationale de sensibilisation', 'événement de sensibilisation'),
    ('Permanence d''accueil téléphonique', 'permanence');

-- 7. Formations exigées par type d'activité
INSERT INTO exiger (idTypeActivite, idFormation)
VALUES
    (1, 1),
    (1, 2),
    (2, 1),
    (3, 1),
    (3, 2),
    (4, 1),
    (5, 1),
    (5, 3);

-- 8. Sessions de formation (IDs 1 à 3 dans cet ordre : correspondent aux sessions 201, 202, 203 du JSON)
INSERT INTO sessionformation (date_debut, date_fin, capaciteMax, statut, idFormation, idLieu)
VALUES
    ('2024-10-12 09:30:00', '2024-10-12 12:30:00', 20, 'réalisée', 1, 3),
    ('2024-12-05 09:30:00', '2024-12-05 17:00:00', 12, 'réalisée', 2, 1),
    ('2026-12-10 09:00:00', '2026-12-10 17:00:00', 15, 'planifiée', 3, 2);

-- 9. Suivi des formations par les bénévoles
INSERT INTO suivre (idBenevole, idSessionFormation, statut, validation)
VALUES
    (2, 1, 'présent', 'acquise'),
    (2, 2, 'présent', 'acquise'),
    (2, 3, 'inscrit', 'sans_objet'),
    (3, 1, 'présent', 'acquise'),
    (3, 2, 'présent', 'acquise'),
    (5, 1, 'présent', 'acquise'),
    (5, 2, 'présent', 'acquise');

-- 10. Activités (IDs 1 à 5 dans cet ordre : correspondent aux activités 101 à 105 du JSON)
INSERT INTO activite (
    intitule, description, date_debut, date_fin, capaciteMax,
    nbbenevoles, inscription_requis, frequentation_libre,
    statut, date_modification, idtypeactivite, idlieu
)
VALUES
    (
        'Atelier : Mieux vivre avec la fatigue chronique',
        'Échanges pratiques et techniques de respiration adaptées. Salle équipée d''un vidéoprojecteur.',
        '2026-11-24 14:00:00', '2026-11-24 16:30:00', 50,
        2, TRUE, NULL,
        'planifiée', '2026-11-10 09:15:00', 1, 1
    ),
    (
        'Conférence : Démarches MDPH et suivi cardiologique',
        'Intervention d''une assistante sociale et d''un médecin du centre de référence.',
        '2026-11-28 18:00:00', '2026-11-28 20:00:00', 40,
        2, TRUE, NULL,
        'planifiée', '2026-11-12 16:40:00', 2, 3
    ),
    (
        'Groupe de parole : Parents d''enfants atteints de Marfan',
        'Temps d''écoute confidentiel entre parents et bénévoles formés.',
        '2026-12-03 18:30:00', '2026-12-03 20:00:00', 25,
        2, TRUE, NULL,
        'planifiée', '2026-11-14 11:20:00', 3, 2
    ),
    (
        'Stand d''information : Journée Maladies Rares',
        'Accueil libre du grand public et distribution de brochures vulgarisées (accès libre).',
        '2026-12-12 10:00:00', '2026-12-12 17:00:00', 30,
        3, FALSE, 0,
        'planifiée', '2026-11-15 14:00:00', 4, 4
    ),
    (
        'Atelier nutrition et protection vasculaire',
        'Reporté suite à l''indisponibilité de l''intervenante diététicienne.',
        '2026-11-19 14:00:00', '2026-11-19 16:00:00', 15,
        1, TRUE, NULL,
        'annulée', '2026-11-15 17:30:00', 1, 1
    );

-- 11. Interventions des bénévoles sur les activités (IDs 1..5 correspondent aux activités 101..105)
INSERT INTO intervenir (idbenevole, idactivite, role, statut)
VALUES
    (2, 1, 'accueil', 'disponible'),
    (3, 2, 'organisation', 'confirmé'),
    (2, 2, 'accueil', 'confirmé'),
    (5, 3, 'animation', 'confirmé');

-- 12. Participants (IDs 1 à 5)
INSERT INTO participant (nom, prenom, email, numero_tel)
VALUES
    ('Moreau', 'Julie', 'julie.moreau@exemple.fr', '06 11 22 33 44'),
    ('Garnier', 'Antoine', 'antoine.garnier@exemple.fr', '06 22 33 44 55'),
    ('Petit', 'Camille', 'camille.petit@exemple.fr', '06 33 44 55 66'),
    ('Laurent', 'Nadia', 'nadia.laurent@exemple.fr', '06 44 55 66 77'),
    ('Simon', 'Marc', 'marc.simon@exemple.fr', '06 55 66 77 88');

-- 13. Inscriptions des participants (activité 1 = atelier 101 avec capacité 3 -> 3 inscrits + 1 en liste_attente)
INSERT INTO inscrire (idparticipant, idactivite, date_inscription, statut, date_annulation)
VALUES
    (1, 1, '2026-11-05 10:00:00', 'inscrit', NULL),
    (2, 1, '2026-11-06 14:20:00', 'inscrit', NULL),
    (3, 1, '2026-11-08 09:10:00', 'inscrit', NULL),
    (4, 1, '2026-11-11 18:45:00', 'liste_attente', NULL),
    (5, 2, '2026-11-12 12:00:00', 'inscrit', NULL);

COMMIT;