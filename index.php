<?php
// =====================================================================
//  Startseite: Beruf und Lehrjahr wählen → passende Bücher anzeigen
// =====================================================================

require_once __DIR__ . '/includes/db.php';

// ---------------------------------------------------------------------
//  1. Auswahl aus der Adresszeile lesen (z. B. index.php?beruf=1&lehrjahr=2)
// ---------------------------------------------------------------------
$gewaehlterBeruf    = isset($_GET['beruf'])    ? (int) $_GET['beruf']    : 0;
$gewaehltesLehrjahr = isset($_GET['lehrjahr']) ? (int) $_GET['lehrjahr'] : 0;
$sucheAktiv         = $gewaehlterBeruf > 0 && $gewaehltesLehrjahr > 0;


// ---------------------------------------------------------------------
//  2. Alle Berufe für das Auswahlfeld holen
// ---------------------------------------------------------------------
$berufe = $pdo->query('SELECT id, bezeichnung, abschluss FROM beruf ORDER BY bezeichnung')->fetchAll();


// ---------------------------------------------------------------------
//  3. Wenn gesucht wurde: Bücher für diesen Beruf und dieses Lehrjahr
// ---------------------------------------------------------------------
$lehrmittelListe = [];
$angeboteProBuch = [];

if ($sucheAktiv) {
    // Welche Bücher braucht dieser Beruf in diesem Lehrjahr?
    $abfrage = $pdo->prepare('
        SELECT l.id, l.titel, l.autor, l.fach, l.neupreis_chf
        FROM lehrmittel l
        JOIN beruf_lehrmittel bl ON bl.lehrmittel_id = l.id
        WHERE bl.beruf_id = :beruf AND bl.lehrjahr = :lehrjahr
        ORDER BY l.fach, l.titel
    ');
    $abfrage->execute(['beruf' => $gewaehlterBeruf, 'lehrjahr' => $gewaehltesLehrjahr]);
    $lehrmittelListe = $abfrage->fetchAll();

    // Alle aktiven Inserate zu diesen Büchern auf einmal holen
    if ($lehrmittelListe) {
        $ids = array_column($lehrmittelListe, 'id');
        $platzhalter = implode(',', array_fill(0, count($ids), '?'));

        $abfrage = $pdo->prepare("
            SELECT i.id, i.lehrmittel_id, i.zustand, i.hat_notizen, i.preis_chf, b.vorname
            FROM inserat i
            JOIN benutzer b ON b.id = i.verkaeufer_id
            WHERE i.status = 'aktiv' AND i.lehrmittel_id IN ($platzhalter)
            ORDER BY i.preis_chf
        ");
        $abfrage->execute($ids);

        // Inserate nach Buch sortieren: $angeboteProBuch[lehrmittel_id] = [...]
        foreach ($abfrage->fetchAll() as $inserat) {
            $angeboteProBuch[$inserat['lehrmittel_id']][] = $inserat;
        }
    }
}


// ---------------------------------------------------------------------
//  4. Ohne Suche: die neusten Inserate zeigen
// ---------------------------------------------------------------------
$neusteInserate = [];
if (!$sucheAktiv) {
    $neusteInserate = $pdo->query("
        SELECT i.id, i.zustand, i.hat_notizen, i.preis_chf, l.titel, l.fach
        FROM inserat i
        JOIN lehrmittel l ON l.id = i.lehrmittel_id
        WHERE i.status = 'aktiv'
        ORDER BY i.erstellt_am DESC, i.id DESC
        LIMIT 6
    ")->fetchAll();
}


// ---------------------------------------------------------------------
//  5. Seite ausgeben
// ---------------------------------------------------------------------
$seitentitel = 'Bücher finden';
require __DIR__ . '/includes/header.php';
?>

<!-- Filterbereich: laut CD in Hellblau -->
<section class="filter">
    <h1>Schulbücher günstig von anderen Lernenden</h1>
    <p>Wähle deinen Beruf und dein Lehrjahr – wir zeigen dir, welche Bücher du brauchst und wer sie verkauft.</p>

    <form method="get" action="index.php" class="suche">
        <label>
            Beruf
            <select name="beruf" required>
                <option value="">Bitte wählen …</option>
                <?php foreach ($berufe as $beruf): ?>
                    <option value="<?= $beruf['id'] ?>" <?= $beruf['id'] == $gewaehlterBeruf ? 'selected' : '' ?>>
                        <?= e($beruf['bezeichnung'] . ' ' . $beruf['abschluss']) ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </label>

        <label>
            Lehrjahr
            <select name="lehrjahr" required>
                <option value="">Bitte wählen …</option>
                <?php for ($jahr = 1; $jahr <= 4; $jahr++): ?>
                    <option value="<?= $jahr ?>" <?= $jahr === $gewaehltesLehrjahr ? 'selected' : '' ?>>
                        <?= $jahr ?>. Lehrjahr
                    </option>
                <?php endfor; ?>
            </select>
        </label>

        <button type="submit">Bücher anzeigen</button>
    </form>
</section>


<?php if ($sucheAktiv): ?>

    <h2 class="abschnitt">Deine Bücher für das <?= $gewaehltesLehrjahr ?>. Lehrjahr</h2>

    <?php if (!$lehrmittelListe): ?>
        <p class="hinweis">Für diese Auswahl sind noch keine Bücher erfasst.</p>
    <?php endif; ?>

    <div class="buchliste">
        <?php foreach ($lehrmittelListe as $buch): ?>
            <?php $angebote = $angeboteProBuch[$buch['id']] ?? []; ?>
            <article class="buch">
                <div class="buch-kopf">
                    <span class="fach"><?= e($buch['fach']) ?></span>
                    <h3><?= e($buch['titel']) ?></h3>
                    <p class="klein"><?= e($buch['autor']) ?> · Neupreis <?= chf($buch['neupreis_chf']) ?></p>
                </div>

                <?php if ($angebote): ?>
                    <ul class="angebote">
                        <?php foreach ($angebote as $angebot): ?>
                            <li>
                                <a href="inserat.php?id=<?= $angebot['id'] ?>">
                                    <span class="preis"><?= chf($angebot['preis_chf']) ?></span>
                                    <span><?= e($angebot['zustand']) ?></span>
                                    <?php if ($angebot['hat_notizen']): ?>
                                        <span class="ausgefuellt">ausgefüllt</span>
                                    <?php endif; ?>
                                    <span class="klein">von <?= e($angebot['vorname']) ?></span>
                                </a>
                            </li>
                        <?php endforeach; ?>
                    </ul>
                <?php else: ?>
                    <p class="klein keine">Im Moment verkauft niemand dieses Buch.</p>
                <?php endif; ?>
            </article>
        <?php endforeach; ?>
    </div>

<?php else: ?>

    <h2 class="abschnitt">Neu auf StudySwap</h2>
    <div class="karten">
        <?php foreach ($neusteInserate as $inserat): ?>
            <a class="karte" href="inserat.php?id=<?= $inserat['id'] ?>">
                <span class="fach"><?= e($inserat['fach']) ?></span>
                <h3><?= e($inserat['titel']) ?></h3>
                <div class="karte-unten">
                    <span class="preis"><?= chf($inserat['preis_chf']) ?></span>
                    <span class="klein"><?= e($inserat['zustand']) ?></span>
                    <?php if ($inserat['hat_notizen']): ?>
                        <span class="ausgefuellt">ausgefüllt</span>
                    <?php endif; ?>
                </div>
            </a>
        <?php endforeach; ?>
    </div>

<?php endif; ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
