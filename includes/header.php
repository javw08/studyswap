<?php
// Kopfbereich, der auf jeder Seite gleich ist.
// Vor dem Einbinden kann eine Seite $seitentitel setzen.
$seitentitel = $seitentitel ?? 'StudySwap';
?>
<!DOCTYPE html>
<html lang="de-CH">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= e($seitentitel) ?> | StudySwap</title>
    <link rel="icon" type="image/png" href="img/favicon.png">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

<!-- Kopfzeile: Logo im Querformat, laut CD nur auf Weiss -->
<header class="kopf">
    <div class="inhalt kopf-inhalt">
        <a href="index.php" class="logo">
            <img src="img/logo.png" alt="StudySwap">
        </a>
        <nav class="navigation">
            <a href="index.php">Bücher finden</a>
        </nav>
    </div>
</header>

<main class="inhalt">
