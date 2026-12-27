<?php

declare(strict_types=1);

// Load the package without Composer: require this file once.
foreach (['Enums', 'Results', 'CircuitsException', 'Library', 'Table', 'Native', 'Circuits'] as $name) {
    require_once __DIR__ . '/' . $name . '.php';
}
