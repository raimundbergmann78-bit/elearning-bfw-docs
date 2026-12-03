-- E-Learning-Plattform BFW – Datenbankstruktur (SQLite)
-- Die ganze Datenbank ist eine Datei: daten/elearning.sqlite
--
-- Einrichten (legt die Datei an und führt diese Datei aus):
--   php tools/datenbank_anlegen.php            (mit --testdaten zusätzlich Beispiel-Kategorien)

-- Nur EIN Admin: Er stellt die Nuggets ein. Ausbilder geben ihr iSpring-ZIP bei ihm ab.
CREATE TABLE admin (
  admin_id      INTEGER PRIMARY KEY AUTOINCREMENT,
  benutzername  VARCHAR(50)  NOT NULL UNIQUE COLLATE NOCASE,   -- z. B. admin
  anzeigename   VARCHAR(60)  NOT NULL,                         -- steht oben rechts in der Verwaltung
  passwort_hash VARCHAR(255) NOT NULL,                         -- nur der Hash, nie das Passwort
  letzter_login DATETIME     NULL,
  fehlversuche  INTEGER      NOT NULL DEFAULT 0,               -- falsche Passwörter hintereinander
  gesperrt_bis  INTEGER      NULL                              -- Login gesperrt bis (Unix-Zeit), nach 3 Fehlversuchen
);

CREATE TABLE kategorie (
  kategorie_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name         VARCHAR(60)  NOT NULL UNIQUE COLLATE NOCASE,
  beschreibung VARCHAR(500) NOT NULL DEFAULT '',
  bild         VARCHAR(255) NULL,               -- Dateiname in uploads/kategorien/
  sortierung   INTEGER      NOT NULL DEFAULT 0,
  erstellt_am  DATETIME     NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE TABLE nugget (
  nugget_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  kategorie_id INTEGER      NOT NULL,
  titel        VARCHAR(100) NOT NULL COLLATE NOCASE,
  beschreibung VARCHAR(500) NOT NULL DEFAULT '',
  typ          VARCHAR(20)  NOT NULL DEFAULT 'ispring',
  startdatei   VARCHAR(255) NOT NULL DEFAULT 'index.html',   -- Startverweis = nuggets/{nugget_id}/{startdatei}
  erstellt_am  DATETIME     NOT NULL DEFAULT (datetime('now', 'localtime')),
  geaendert_am DATETIME     NULL,
  CONSTRAINT fk_nugget_kategorie FOREIGN KEY (kategorie_id)
    REFERENCES kategorie(kategorie_id) ON DELETE RESTRICT       -- Kategorie mit Nuggets kann nicht gelöscht werden
);

-- Schneller suchen: alle Nuggets einer Kategorie (SQLite legt für Fremdschlüssel keinen Index an)
CREATE INDEX nugget_kategorie ON nugget(kategorie_id);

-- Änderungszeit automatisch setzen (wie „ON UPDATE CURRENT_TIMESTAMP“ bei MySQL)
CREATE TRIGGER nugget_geaendert AFTER UPDATE ON nugget
BEGIN
  UPDATE nugget SET geaendert_am = datetime('now', 'localtime') WHERE nugget_id = NEW.nugget_id;
END;
