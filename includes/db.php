<?php
// =====================================================================
//  Verbindung zur Datenbank
//  Diese Datei wird oben in jeder Seite mit require_once eingebunden.
// =====================================================================

require_once __DIR__ . '/../config.php';

try {
    // PDO = die Verbindung zwischen PHP und MySQL
    $pdo = new PDO(
        'mysql:host=' . DB_HOST . ';dbname=' . DB_NAME . ';charset=utf8mb4',
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION, // Fehler anzeigen statt still scheitern
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,       // Ergebnisse als ['spalte' => wert]
        ]
    );
} catch (PDOException $fehler) {
    http_response_code(500);
    exit('Keine Verbindung zur Datenbank. Stimmen die Angaben in config.php?');
}


// ---------------------------------------------------------------------
//  Kleine Hilfsfunktionen, die auf allen Seiten gebraucht werden
// ---------------------------------------------------------------------

// Text sicher ausgeben (schützt vor eingeschleustem HTML/JavaScript)
function e($text): string
{
    return htmlspecialchars((string) $text, ENT_QUOTES, 'UTF-8');
}

// Preis schön formatieren, z. B. 1234.5 → CHF 1'234.50
function chf($betrag): string
{
    return 'CHF ' . number_format((float) $betrag, 2, '.', "'");
}
