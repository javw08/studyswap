<?php
// =====================================================================
//  Detailseite eines Inserats (z. B. inserat.php?id=3)
// =====================================================================

require_once __DIR__ . '/includes/db.php';

$inseratId = isset($_GET['id']) ? (int) $_GET['id'] : 0;

// ---------------------------------------------------------------------
//  1. Inserat mit Buch, Verkäufer/in und Schule aus der Datenbank holen
// ---------------------------------------------------------------------
$abfrage = $pdo->prepare('
    SELECT i.id, i.zustand, i.hat_notizen, i.preis_chf, i.beschreibung, i.status, i.erstellt_am,
           l.titel, l.autor, l.verlag, l.isbn, l.fach, l.neupreis_chf,
           b.vorname, s.name AS schule
    FROM inserat i
    JOIN lehrmittel l ON l.id = i.lehrmittel_id
    JOIN benutzer   b ON b.id = i.verkaeufer_id
    LEFT JOIN schule s ON s.id = b.schule_id
    WHERE i.id = :id
');
$abfrage->execute(['id' => $inseratId]);
$inserat = $abfrage->fetch();

// Gibt es das Inserat nicht? → Fehlermeldung
if (!$inserat) {
    http_response_code(404);
    $seitentitel = 'Nicht gefunden';
    require __DIR__ . '/includes/header.php';
    echo '<p class="hinweis">Dieses Inserat gibt es nicht (mehr). <a href="index.php">Zurück zur Suche</a></p>';
    require __DIR__ . '/includes/footer.php';
    exit;
}

// ---------------------------------------------------------------------
//  2. Fotos zum Inserat holen
// ---------------------------------------------------------------------
$abfrage = $pdo->prepare('SELECT pfad FROM foto WHERE inserat_id = :id ORDER BY reihenfolge');
$abfrage->execute(['id' => $inseratId]);
$fotos = $abfrage->fetchAll();

// Wie viel spart man gegenüber dem Neupreis? (in Franken und Prozent)
$ersparnis        = $inserat['neupreis_chf'] - $inserat['preis_chf'];
$ersparnisProzent = $inserat['neupreis_chf'] > 0
    ? round($ersparnis / $inserat['neupreis_chf'] * 100)
    : 0;


// ---------------------------------------------------------------------
//  3. Seite ausgeben
// ---------------------------------------------------------------------
$seitentitel = $inserat['titel'];
require __DIR__ . '/includes/header.php';
?>

<p class="zurueck"><a href="javascript:history.back()">← Zurück</a></p>

<article class="detail">
    <div class="detail-bild">
        <?php if ($fotos): ?>
            <?php foreach ($fotos as $foto): ?>
                <img src="<?= e($foto['pfad']) ?>" alt="Foto von <?= e($inserat['titel']) ?>">
            <?php endforeach; ?>
        <?php else: ?>
            <div class="kein-foto">
                <img src="img/bildmarke.png" alt="">
                Noch kein Foto
            </div>
        <?php endif; ?>
    </div>

    <div class="detail-text">
        <span class="fach"><?= e($inserat['fach']) ?></span>
        <h1><?= e($inserat['titel']) ?></h1>
        <p class="klein">
            <?= e($inserat['autor']) ?> · <?= e($inserat['verlag']) ?> · ISBN <?= e($inserat['isbn']) ?>
        </p>

        <p class="preis preis-gross"><?= chf($inserat['preis_chf']) ?></p>
        <?php if ($ersparnis > 0): ?>
            <p class="spar">Du sparst <?= chf($ersparnis) ?> (<?= $ersparnisProzent ?> %) gegenüber dem Neupreis von <?= chf($inserat['neupreis_chf']) ?></p>
        <?php endif; ?>

        <ul class="fakten">
            <li><strong>Zustand:</strong> <?= e($inserat['zustand']) ?></li>
            <li>
                <strong>Notizen:</strong>
                <?= $inserat['hat_notizen'] ? '<span class="ausgefuellt">ausgefüllt</span> Es wurde reingeschrieben' : 'Nein, sauber' ?>
            </li>
            <li><strong>Verkauft von:</strong> <?= e($inserat['vorname']) ?><?= $inserat['schule'] ? ', ' . e($inserat['schule']) : '' ?></li>
            <li><strong>Inseriert am:</strong> <?= date('d.m.Y', strtotime($inserat['erstellt_am'])) ?></li>
        </ul>

        <?php if ($inserat['beschreibung']): ?>
            <h2>Beschreibung</h2>
            <p><?= nl2br(e($inserat['beschreibung'])) ?></p>
        <?php endif; ?>

        <?php if ($inserat['status'] === 'aktiv'): ?>
            <button class="kaufen" disabled title="Kommt in einem nächsten Schritt">Kaufen (kommt bald)</button>
        <?php else: ?>
            <p class="hinweis">Dieses Buch ist bereits <?= e($inserat['status']) ?>.</p>
        <?php endif; ?>
    </div>
</article>

<?php require __DIR__ . '/includes/footer.php'; ?>
