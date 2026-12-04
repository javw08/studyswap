-- =====================================================================
--  StudySwap – Datenbank (Modul M290)
--  Basiert auf dem ER-Modell Version 3 (Stand 13.11.2026)
--
--  So benutzt ihr diese Datei:
--  1. In Plesk die Datenbank «studyswap» anlegen
--  2. Bei der Datenbank auf «phpMyAdmin» klicken
--  3. Links die Datenbank anklicken, oben den Reiter «SQL» öffnen
--  4. Den ganzen Inhalt dieser Datei einfügen und auf «OK» klicken
-- =====================================================================

SET NAMES utf8mb4;

-- Falls die Tabellen schon existieren: zuerst löschen (in umgekehrter Reihenfolge)
DROP TABLE IF EXISTS bewertung;
DROP TABLE IF EXISTS foto;
DROP TABLE IF EXISTS inserat;
DROP TABLE IF EXISTS bestellung;
DROP TABLE IF EXISTS adresse;
DROP TABLE IF EXISTS benutzer;
DROP TABLE IF EXISTS beruf_lehrmittel;
DROP TABLE IF EXISTS lehrmittel;
DROP TABLE IF EXISTS beruf;
DROP TABLE IF EXISTS schule;


-- ---------------------------------------------------------------------
--  Entität: schule
-- ---------------------------------------------------------------------
CREATE TABLE schule (
    id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name    VARCHAR(100) NOT NULL,
    ort     VARCHAR(100) NOT NULL,
    kanton  CHAR(2)      NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: beruf
-- ---------------------------------------------------------------------
CREATE TABLE beruf (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    bezeichnung  VARCHAR(100) NOT NULL,
    abschluss    VARCHAR(20)  NOT NULL,          -- z. B. EFZ oder EBA
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: lehrmittel
-- ---------------------------------------------------------------------
CREATE TABLE lehrmittel (
    id            INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    isbn          VARCHAR(17)   NOT NULL,
    titel         VARCHAR(200)  NOT NULL,
    autor         VARCHAR(150)  NULL,
    verlag        VARCHAR(100)  NULL,
    fach          VARCHAR(80)   NOT NULL,
    neupreis_chf  DECIMAL(6,2)  NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_lehrmittel_isbn (isbn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Beziehung: beruf «braucht» lehrmittel  (m:n, mit Attribut lehrjahr)
-- ---------------------------------------------------------------------
CREATE TABLE beruf_lehrmittel (
    beruf_id       INT UNSIGNED     NOT NULL,
    lehrmittel_id  INT UNSIGNED     NOT NULL,
    lehrjahr       TINYINT UNSIGNED NOT NULL,     -- 1 bis 4
    PRIMARY KEY (beruf_id, lehrmittel_id, lehrjahr),
    CONSTRAINT fk_bl_beruf      FOREIGN KEY (beruf_id)      REFERENCES beruf (id)      ON DELETE CASCADE,
    CONSTRAINT fk_bl_lehrmittel FOREIGN KEY (lehrmittel_id) REFERENCES lehrmittel (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: benutzer
--  Beziehungen: benutzer «besucht» schule (n:1), benutzer «lernt» beruf (n:1)
-- ---------------------------------------------------------------------
CREATE TABLE benutzer (
    id             INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    vorname        VARCHAR(80)      NOT NULL,
    nachname       VARCHAR(80)      NOT NULL,
    email          VARCHAR(150)     NOT NULL,
    passwort_hash  VARCHAR(255)     NOT NULL,
    rolle          VARCHAR(20)      NOT NULL DEFAULT 'lernende',   -- 'lernende' oder 'admin'
    lehrjahr       TINYINT UNSIGNED NULL,
    erstellt_am    DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    schule_id      INT UNSIGNED     NULL,
    beruf_id       INT UNSIGNED     NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_benutzer_email (email),
    CONSTRAINT fk_benutzer_schule FOREIGN KEY (schule_id) REFERENCES schule (id) ON DELETE SET NULL,
    CONSTRAINT fk_benutzer_beruf  FOREIGN KEY (beruf_id)  REFERENCES beruf (id)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: adresse
--  Beziehung: benutzer «hat» adresse (1:n)
-- ---------------------------------------------------------------------
CREATE TABLE adresse (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    benutzer_id   INT UNSIGNED NOT NULL,
    strasse       VARCHAR(150) NOT NULL,
    plz           CHAR(4)      NOT NULL,
    ort           VARCHAR(100) NOT NULL,
    ist_standard  BOOLEAN      NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    CONSTRAINT fk_adresse_benutzer FOREIGN KEY (benutzer_id) REFERENCES benutzer (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: bestellung
--  Beziehungen: benutzer «bestellt» bestellung (1:n),
--               bestellung «geliefert an» adresse (n:1)
-- ---------------------------------------------------------------------
CREATE TABLE bestellung (
    id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
    kaeufer_id      INT UNSIGNED NOT NULL,
    adresse_id      INT UNSIGNED NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'offen',   -- offen, bezahlt, versendet, erhalten, storniert
    sendungsnummer  VARCHAR(40)  NULL,
    bestellt_am     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    versendet_am    DATETIME     NULL,
    erhalten_am     DATETIME     NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_bestellung_sendungsnummer (sendungsnummer),
    CONSTRAINT fk_bestellung_kaeufer FOREIGN KEY (kaeufer_id) REFERENCES benutzer (id),
    CONSTRAINT fk_bestellung_adresse FOREIGN KEY (adresse_id) REFERENCES adresse (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: inserat
--  Beziehungen: benutzer «verkauft» inserat (1:n),
--               inserat ist «Exemplar von» lehrmittel (n:1),
--               bestellung «enthält» inserat (1:n)
-- ---------------------------------------------------------------------
CREATE TABLE inserat (
    id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
    verkaeufer_id  INT UNSIGNED NOT NULL,
    lehrmittel_id  INT UNSIGNED NOT NULL,
    bestellung_id  INT UNSIGNED NULL,                        -- leer, solange niemand gekauft hat
    zustand        VARCHAR(20)  NOT NULL,                    -- wie neu, gut, gebraucht, stark gebraucht
    hat_notizen    BOOLEAN      NOT NULL DEFAULT FALSE,      -- z. B. gelöste Aufgaben drin
    preis_chf      DECIMAL(6,2) NOT NULL,
    beschreibung   TEXT         NULL,
    status         VARCHAR(20)  NOT NULL DEFAULT 'aktiv',    -- aktiv, reserviert, verkauft
    erstellt_am    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_inserat_verkaeufer FOREIGN KEY (verkaeufer_id) REFERENCES benutzer (id)   ON DELETE CASCADE,
    CONSTRAINT fk_inserat_lehrmittel FOREIGN KEY (lehrmittel_id) REFERENCES lehrmittel (id),
    CONSTRAINT fk_inserat_bestellung FOREIGN KEY (bestellung_id) REFERENCES bestellung (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Entität: foto
--  Beziehung: inserat «zeigt» foto (1:n)
-- ---------------------------------------------------------------------
CREATE TABLE foto (
    id           INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    inserat_id   INT UNSIGNED     NOT NULL,
    pfad         VARCHAR(255)     NOT NULL,              -- z. B. uploads/inserat_3_1.jpg
    reihenfolge  TINYINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_foto_inserat FOREIGN KEY (inserat_id) REFERENCES inserat (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ---------------------------------------------------------------------
--  Beziehung: benutzer «bewertet» bestellung (m:n, mit sterne und kommentar)
-- ---------------------------------------------------------------------
CREATE TABLE bewertung (
    benutzer_id    INT UNSIGNED     NOT NULL,
    bestellung_id  INT UNSIGNED     NOT NULL,
    sterne         TINYINT UNSIGNED NOT NULL,            -- 1 bis 5
    kommentar      TEXT             NULL,
    PRIMARY KEY (benutzer_id, bestellung_id),
    CONSTRAINT fk_bewertung_benutzer   FOREIGN KEY (benutzer_id)   REFERENCES benutzer (id)   ON DELETE CASCADE,
    CONSTRAINT fk_bewertung_bestellung FOREIGN KEY (bestellung_id) REFERENCES bestellung (id) ON DELETE CASCADE,
    CONSTRAINT chk_bewertung_sterne CHECK (sterne BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =====================================================================
--  BEISPIELDATEN zum Testen
--  Alles erfunden (auch die ISBN-Nummern). Später durch echte Daten ersetzen.
--  Passwort der Testbenutzer: test1234
-- =====================================================================

INSERT INTO schule (id, name, ort, kanton) VALUES
(1, 'BBZW Sursee', 'Sursee', 'LU'),
(2, 'BBZW Emmen',  'Emmen',  'LU'),
(3, 'BBZB Luzern', 'Luzern', 'LU');

INSERT INTO beruf (id, bezeichnung, abschluss) VALUES
(1, 'Mediamatiker/in',        'EFZ'),
(2, 'Informatiker/in',        'EFZ'),
(3, 'Kauffrau/Kaufmann',      'EFZ');

INSERT INTO lehrmittel (id, isbn, titel, autor, verlag, fach, neupreis_chf) VALUES
(1, '978-3-0000-0001-1', 'Allgemeinbildung – Gesellschaft 1',    'A. Muster',      'Beispielverlag', 'ABU',           49.00),
(2, '978-3-0000-0002-8', 'Englisch B1 – Coursebook',             'B. Example',     'Musterverlag',   'Englisch',      58.50),
(3, '978-3-0000-0003-5', 'Gestaltung und Typografie',            'C. Beispiel',    'Beispielverlag', 'Gestaltung',    64.00),
(4, '978-3-0000-0004-2', 'Datenbanken mit SQL',                  'D. Muster',      'Technikverlag',  'Informatik',    54.00),
(5, '978-3-0000-0005-9', 'Rechnungswesen – Grundlagen',          'E. Beispiel',    'Musterverlag',   'Rechnungswesen',45.00),
(6, '978-3-0000-0006-6', 'Programmieren mit PHP',                'F. Muster',      'Technikverlag',  'Informatik',    59.00),
(7, '978-3-0000-0007-3', 'Allgemeinbildung – Gesellschaft 2',    'A. Muster',      'Beispielverlag', 'ABU',           49.00),
(8, '978-3-0000-0008-0', 'Marketing und Kommunikation',          'G. Beispiel',    'Musterverlag',   'Marketing',     52.00);

-- Welcher Beruf braucht welches Buch in welchem Lehrjahr
INSERT INTO beruf_lehrmittel (beruf_id, lehrmittel_id, lehrjahr) VALUES
(1, 1, 1), (1, 2, 1), (1, 3, 1),
(1, 7, 2), (1, 4, 2), (1, 6, 2),
(1, 8, 3), (1, 5, 3),
(2, 1, 1), (2, 2, 1), (2, 4, 1),
(2, 7, 2), (2, 6, 2),
(3, 1, 1), (3, 2, 1), (3, 5, 1),
(3, 7, 2), (3, 8, 2);

INSERT INTO benutzer (id, vorname, nachname, email, passwort_hash, rolle, lehrjahr, schule_id, beruf_id) VALUES
(1, 'Lena', 'Muster',   'lena.muster@example.ch',   '$2y$10$SatY1yhO79LvAyM1vNBCmOlAj4RO5RR5B0eCTql3Lrp8vAiNkc2v.', 'lernende', 3, 1, 1),
(2, 'Nico', 'Beispiel', 'nico.beispiel@example.ch', '$2y$10$SatY1yhO79LvAyM1vNBCmOlAj4RO5RR5B0eCTql3Lrp8vAiNkc2v.', 'lernende', 2, 2, 2),
(3, 'Sara', 'Test',     'sara.test@example.ch',     '$2y$10$SatY1yhO79LvAyM1vNBCmOlAj4RO5RR5B0eCTql3Lrp8vAiNkc2v.', 'admin',    4, 3, 3);

INSERT INTO adresse (id, benutzer_id, strasse, plz, ort, ist_standard) VALUES
(1, 1, 'Musterstrasse 1',  '6210', 'Sursee', TRUE),
(2, 2, 'Beispielweg 12',   '6020', 'Emmen',  TRUE),
(3, 3, 'Testgasse 5',      '6003', 'Luzern', TRUE);

INSERT INTO inserat (id, verkaeufer_id, lehrmittel_id, zustand, hat_notizen, preis_chf, beschreibung, status) VALUES
(1, 1, 1, 'gut',         TRUE,  20.00, 'Alle Aufgaben bis Kapitel 6 gelöst, mit Leuchtstift markiert.', 'aktiv'),
(2, 1, 2, 'wie neu',     FALSE, 35.00, 'Kaum benutzt, keine Notizen.',                                  'aktiv'),
(3, 2, 2, 'gebraucht',   TRUE,  18.00, 'Vokabeln mit Bleistift übersetzt.',                             'aktiv'),
(4, 1, 3, 'gut',         FALSE, 30.00, 'Umschlag leicht abgegriffen.',                                  'aktiv'),
(5, 2, 4, 'wie neu',     TRUE,  25.00, 'Alle SQL-Übungen gelöst – sehr praktisch für die Prüfung!',     'aktiv'),
(6, 3, 5, 'stark gebraucht', TRUE, 10.00, 'Viele Notizen, aber alles lesbar.',                        'aktiv'),
(7, 3, 1, 'gebraucht',   FALSE, 15.00, NULL,                                                            'verkauft');
