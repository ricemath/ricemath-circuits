<?php

declare(strict_types=1);

// Loader order and the text of the error that names what was tried.

require __DIR__ . '/common.php';

use RiceMath\Circuits\Circuits;
use RiceMath\Circuits\CircuitsException;
use RiceMath\Circuits\ErrorKind;
use RiceMath\Circuits\Library;

$good = getenv('RICEMATH_CIRCUITS_LIB');
check($good !== false && is_file($good), 'run this test with RICEMATH_CIRCUITS_LIB set to the built library');

putenv('RICEMATH_CIRCUITS_LIB=/nonexistent/folder/' . Library::fileName());
Library::reset();
try {
    Circuits::rcCutoffHz(1.0, 1.0);
    check(false, 'a missing library must raise an error');
} catch (CircuitsException $error) {
    check($error->kind === ErrorKind::Library, 'the kind is Library');
    $text = $error->reason;
    foreach (['RICEMATH_CIRCUITS_LIB', '/nonexistent/folder/', 'php/lib', 'system'] as $part) {
        check(str_contains($text, $part), "the error does not name $part: $text");
    }
    $order = [strpos($text, 'RICEMATH_CIRCUITS_LIB'), strpos($text, 'php/lib'), strpos($text, 'system')];
    check($order[0] < $order[1] && $order[1] < $order[2], 'the order is variable, folder, system');
}

putenv('RICEMATH_CIRCUITS_LIB=' . $good);
Library::reset();
check(abs(Circuits::rcCutoffHz(10000.0, 1e-8) - 1591.5494309189535) < 1e-9, 'the library loads from the variable');
echo "loader_test ok\n";
