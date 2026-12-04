# StudySwap

Schulbuch-Marktplatz von Lernenden für Lernende – Projektarbeit Modul M290.

## Ordner und Dateien

| Datei / Ordner | Was drin ist |
|---|---|
| `index.php` | Startseite: Beruf und Lehrjahr wählen, passende Bücher und Angebote sehen |
| `inserat.php` | Detailseite eines Inserats |
| `includes/db.php` | Verbindung zur Datenbank und Hilfsfunktionen |
| `includes/header.php`, `includes/footer.php` | Kopf und Fuss, die auf jeder Seite gleich sind |
| `css/style.css` | Aussehen nach dem CD-Manual (Farben, Arial) |
| `img/` | Logo (Querformat), Bildmarke und Favicon |
| `datenbank/studyswap.sql` | Alle Tabellen nach dem ER-Modell v3 plus Testdaten |
| `config.example.php` | Vorlage für die Zugangsdaten |
| `config.php` | Echte Zugangsdaten – **nicht auf GitHub** |

## Einrichten

1. In Plesk die Datenbank `studyswap` mit Benutzer und Passwort anlegen.
2. In phpMyAdmin den Inhalt von `datenbank/studyswap.sql` im Reiter «SQL» ausführen.
3. In `config.php` Benutzername und Passwort aus Plesk eintragen.
4. Alle Dateien in Plesk unter «Dateien» in den Ordner `httpdocs` hochladen.

Testbenutzer: `lena.muster@example.ch`, Passwort `test1234`.
