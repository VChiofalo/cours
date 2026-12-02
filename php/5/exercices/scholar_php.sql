-- =====================================================================
-- Base de données scholar : complément pour le cours PHP (partie V)
-- Ajoute la table `account` : les comptes qui permettent de se connecter au site
-- SGBD : MySQL 8 (à importer sur le serveur MySQL, pas MariaDB)
-- À exécuter APRÈS scholar.sql
-- =====================================================================

USE scholar;

-- ---------------------------------------------------------------------
-- Table `account` : les comptes du site
--   role = 'student' : compte d'un élève, relié à sa ligne de `student`
--   role = 'teacher' : enseignant
--   role = 'admin'   : administrateur
--
-- Règle de gestion : un compte 'student' est relié à un élève, les autres
-- comptes ne le sont pas. MySQL interdit d'utiliser dans une contrainte CHECK
-- une colonne qui a une action référentielle (ON DELETE CASCADE) : cette règle
-- est donc vérifiée par l'application, en PHP.
-- ---------------------------------------------------------------------
CREATE TABLE account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    role ENUM('student', 'teacher', 'admin') NOT NULL DEFAULT 'student',
    student_id INT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_account_email UNIQUE (email),
    CONSTRAINT uq_account_student UNIQUE (student_id),
    CONSTRAINT fk_account_student FOREIGN KEY (student_id)
        REFERENCES student(student_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- Comptes de test
-- Le mot de passe de TOUS les comptes est : Campus2026!
-- La colonne `password` contient son hachage, produit par password_hash()
-- ---------------------------------------------------------------------
INSERT INTO account (email, password, display_name, role, student_id) VALUES
('martine.garnier@scholar.fr', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Martine Garnier', 'admin', NULL),
('julien.roux@scholar.fr', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Julien Roux', 'teacher', NULL),
('nadia.haddad@scholar.fr', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Nadia Haddad', 'teacher', NULL),
('alice.dupont@mail.com', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Alice Dupont', 'student', 1),
('claire.lemoine@mail.com', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Claire Lemoine', 'student', 3),
('noah.brunet@mail.com', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Noah Brunet', 'student', 13),
('sebastien.vidal@mail.com', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Sébastien Vidal', 'student', 37),
('ibrahima.ndiaye@mail.com', '$2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2', 'Ibrahima N''Diaye', 'student', 41);

-- Vérification
SELECT a.account_id, a.email, a.role, a.display_name, s.first_name, s.last_name
FROM account AS a
LEFT JOIN student AS s ON s.student_id = a.student_id
ORDER BY a.account_id;
