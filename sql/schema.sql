create table Benevole
(
    idBenevole    serial primary key,
    nom           varchar(50)  not null,
    prenom        varchar(50)  not null,
    email         varchar(100) not null unique,
    numero_tel    varchar(15),
    date_arrivee  date         not null,
    date_depart   date,
    profil_acces varchar(50)  not null check ( profil_acces in ('administrateur', 'responsable_ateliers', 'responsable_formations', 'tresorier', 'benevole')),
    mdp           varchar(300) not null
);

create table Competence
(
    idCompetence serial primary key,
    libelle      varchar(150)
);

create table Participant
(
    idParticipant serial primary key,
    nom           varchar(50)  not null,
    prenom        varchar(50)  not null,
    email         varchar(100) not null unique,
    numero_tel    varchar(15),
        constraint ck_participant_contact check (email is not null or numero_tel is not null)
);

create table TypeActivite
(
    idTypeActivite serial primary key,
    libelle        varchar(100),
    categorie      varchar(50)
);

create table Lieu
(
    idLieu  serial primary key,
    nom     varchar(100),
    adresse text
);

create table Activite
(
    idActivite          serial primary key,
    intitule            varchar(200) not null,
    description         text,
    date_debut          date         not null,
    date_fin            date         not null,
    capaciteMax         integer      not null,
    nbBenevoles         integer check ( nbBenevoles is null or nbBenevoles <= 0 or nbBenevoles != capaciteMax),
    inscription_requis  boolean      not null,
    frequentation_libre integer check ( frequentation_libre is null or frequentation_libre >= 0 ),
    statut              varchar(50) not null check ( statut in ('planifiée', 'réalisée', 'annulée')),
    date_modification   date,
    idTypeActivite      integer      not null references TypeActivite (idTypeActivite),
    idLieu              integer      not null references Lieu (idLieu)
);

CREATE TABLE Formation
(
    idFormation         serial primary key,
    intitule            varchar(200) not null,
    description         text,
    obligatoire         boolean      not null,
    duree_validite_mois integer check (duree_validite_mois is null or duree_validite_mois > 0)
);

create table SessionFormation
(
    idSessionFormation serial PRIMARY KEY,
    date_debut         date        not null,
    date_fin           date        not null,
    capaciteMax        integer     not null,
    statut             varchar(20) not null CHECK (statut in ('planifiée', 'réalisée', 'annulée')),
    idFormation        integer     not null references Formation (idFormation),
    idLieu             integer     not null references Lieu (idLieu)
);

create table Posseder
(
    idBenevole   integer not null references Benevole (idBenevole) on delete cascade,
    idCompetence integer not null references competence (idCompetence) on delete cascade,
    PRIMARY KEY (idBenevole, idCompetence)
);

create table Intervenir
(
    idBenevole integer not null references Benevole (idBenevole) on delete cascade,
    idActivite integer not null references Activite (idActivite) on delete cascade,
    role       varchar(20) check  (role in ('animation', 'accueil', 'organisation')),
    statut     varchar(20) not null check (statut in ('disponible', 'confirmé', 'présent')),
    PRIMARY KEY (idBenevole, idActivite)
);

create table Inscrire
(
    idParticipant    integer     not null references participant (idParticipant) on delete cascade,
    idActivite       integer     not null references activite (idActivite) on delete cascade,
    date_inscription TIMESTAMP   not null,
    statut           varchar(20) not null CHECK (statut IN ('inscrit', 'liste_attente', 'annulé', 'présent', 'absent')),
    date_annulation  TIMESTAMP,
    PRIMARY KEY (idParticipant, idActivite)
);

create table Suivre
(
    idBenevole         integer     not null references Benevole (idBenevole) on delete cascade,
    idSessionFormation integer     not null references SessionFormation (idSessionFormation) on delete cascade,
    statut             varchar(20) not null CHECK (statut IN ('inscrit', 'présent', 'absent', 'annulé')),
    validation         varchar(20),
    PRIMARY KEY (idBenevole, idSessionFormation)
);

create table exiger
(
    idTypeActivite integer not null references TypeActivite (idTypeActivite) on delete cascade,
    idFormation    integer not null references Formation (idFormation) on delete cascade,
    PRIMARY KEY (idTypeActivite, idFormation)
);

commit;