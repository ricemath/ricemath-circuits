<?php

declare(strict_types=1);

// Each function of the C headers has a method in the package or a reason in not-in-this-package.tsv.

require __DIR__ . '/common.php';

use RiceMath\Circuits\Circuits;

$names = headerFunctions();
check(count($names) > 0, 'no function was found in the C header');

$reasons = [];
foreach (file(dirname(__DIR__) . '/not-in-this-package.tsv', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
    if (str_starts_with($line, '#')) {
        continue;
    }
    $fields = explode("\t", $line);
    check(count($fields) === 2 && trim($fields[1]) !== '', "not-in-this-package.tsv: bad line: $line");
    $reasons[$fields[0]] = $fields[1];
}

$missing = [];
foreach ($names as $name) {
    if (!method_exists(Circuits::class, camel($name)) && !isset($reasons[$name])) {
        $missing[] = $name;
    }
}
check($missing === [], 'no PHP call and no line in not-in-this-package.tsv for: ' . implode(', ', $missing));
foreach (array_keys($reasons) as $name) {
    check(in_array($name, $names, true), "not-in-this-package.tsv names a function that is not in the header: $name");
}
echo 'coverage_test ok: ', count($names), ' functions, ', count($reasons), " with a reason\n";
