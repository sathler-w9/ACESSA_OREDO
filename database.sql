-- ==========================================
-- BANCO DE DADOS
-- ==========================================

DROP DATABASE IF EXISTS acessa_oredo;

CREATE DATABASE acessa_oredo
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE acessa_oredo;

-- ==========================================
-- USUÁRIOS
-- ==========================================

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    access_key VARCHAR(30) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- EQUIPAMENTOS
-- ==========================================

CREATE TABLE equipments (
    id INT AUTO_INCREMENT PRIMARY KEY,

    name VARCHAR(100) NOT NULL UNIQUE,

    type ENUM(
        'NOTEBOOK',
        'TABLET'
    ) NOT NULL,

    status ENUM(
        'DISPONIVEL',
        'QUEBRADO',
        'MANUTENCAO'
    ) DEFAULT 'DISPONIVEL',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- HORÁRIOS
-- ==========================================

CREATE TABLE timeslots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    time TIME NOT NULL UNIQUE
);

-- ==========================================
-- RESERVAS
-- ==========================================

CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NOT NULL,
    equipment_id INT NOT NULL,
    timeslot_id INT NOT NULL,

    reservation_date DATE NOT NULL,

    purpose TEXT NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    FOREIGN KEY (equipment_id)
        REFERENCES equipments(id)
        ON DELETE CASCADE,

    FOREIGN KEY (timeslot_id)
        REFERENCES timeslots(id)
        ON DELETE CASCADE,

    UNIQUE (
        equipment_id,
        reservation_date,
        timeslot_id
    )
);

-- ==========================================
-- LOGS
-- ==========================================

CREATE TABLE logs (
    id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NULL,

    action VARCHAR(255) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE SET NULL
);

-- ==========================================
-- ÍNDICES
-- ==========================================

CREATE INDEX idx_user_id
ON reservations(user_id);

CREATE INDEX idx_equipment_id
ON reservations(equipment_id);

CREATE INDEX idx_timeslot_id
ON reservations(timeslot_id);

CREATE INDEX idx_reservation_date
ON reservations(reservation_date);

-- ==========================================
-- HORÁRIOS DO ACESSA
-- 17h às 22h
-- ==========================================

INSERT INTO timeslots(time) VALUES
('17:00:00'),
('18:00:00'),
('19:00:00'),
('20:00:00'),
('21:00:00');

-- ==========================================
-- ADMINISTRADOR
-- Gerar hash real no Flask
-- ==========================================

INSERT INTO users (
    name,
    access_key,
    password_hash,
    is_admin
)
VALUES (
    'Administrador',
    'admin',
    'HASH_ADMIN',
    TRUE
);

-- ==========================================
-- 52 NOTEBOOKS FUNCIONANDO
-- ==========================================

DELIMITER $$

CREATE PROCEDURE inserir_notebooks_funcionando()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 52 DO

        INSERT INTO equipments (
            name,
            type,
            status
        )
        VALUES (
            CONCAT(
                'Notebook ',
                LPAD(i,2,'0')
            ),
            'NOTEBOOK',
            'DISPONIVEL'
        );

        SET i = i + 1;

    END WHILE;
END $$

DELIMITER ;

CALL inserir_notebooks_funcionando();

DROP PROCEDURE inserir_notebooks_funcionando;

-- ==========================================
-- 30 NOTEBOOKS QUEBRADOS
-- ==========================================

DELIMITER $$

CREATE PROCEDURE inserir_notebooks_quebrados()
BEGIN

    DECLARE i INT DEFAULT 53;

    WHILE i <= 82 DO

        INSERT INTO equipments (
            name,
            type,
            status
        )
        VALUES (
            CONCAT(
                'Notebook ',
                LPAD(i,2,'0')
            ),
            'NOTEBOOK',
            'QUEBRADO'
        );

        SET i = i + 1;

    END WHILE;

END $$

DELIMITER ;

CALL inserir_notebooks_quebrados();

DROP PROCEDURE inserir_notebooks_quebrados;

-- ==========================================
-- 24 TABLETS FUNCIONANDO
-- ==========================================

DELIMITER $$

CREATE PROCEDURE inserir_tablets()
BEGIN

    DECLARE i INT DEFAULT 1;

    WHILE i <= 24 DO

        INSERT INTO equipments (
            name,
            type,
            status
        )
        VALUES (
            CONCAT(
                'Tablet ',
                LPAD(i,2,'0')
            ),
            'TABLET',
            'DISPONIVEL'
        );

        SET i = i + 1;

    END WHILE;

END $$

DELIMITER ;

CALL inserir_tablets();

DROP PROCEDURE inserir_tablets;

-- ==========================================
-- CONSULTA DASHBOARD
-- ==========================================

SELECT
    type,
    status,
    COUNT(*) AS quantidade
FROM equipments
GROUP BY
    type,
    status
ORDER BY
    type,
    status;
    
    USE acessa_oredo;

SELECT COUNT(*) FROM equipments;

SELECT * FROM timeslots;

SELECT * FROM users;