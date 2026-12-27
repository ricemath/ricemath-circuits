<?php

declare(strict_types=1);

// Errors: the fields of the C error detail reach the exception; no PHP message appears.

require __DIR__ . '/common.php';

use RiceMath\Circuits\Circuits;
use RiceMath\Circuits\CircuitsException;
use RiceMath\Circuits\ErrorKind;
use RiceMath\Circuits\Measured;

function caught(callable $call): CircuitsException
{
    try {
        $call();
    } catch (CircuitsException $error) {
        return $error;
    }
    check(false, 'no exception');
}

$e = caught(fn () => Circuits::rcCutoffHz(-1.0, 1e-8));
check($e->kind === ErrorKind::Invalid && $e->argument === 'r' && $e->reason === 'must be above 0', 'invalid input');
check($e->getMessage() === 'Invalid r must be above 0', 'message');

$e = caught(fn () => Circuits::adcCode(1.0, 0.0, 8));
check($e->kind === ErrorKind::Invalid && $e->argument === 'v_ref', 'adcCode: ' . $e->getMessage());

$e = caught(fn () => Circuits::deltaToWyePropagate([1.0, 2.0], [0.1, 0.1], null));
check($e->kind === ErrorKind::Length, 'length of the lists');
$e = caught(fn () => Circuits::deltaToWyePropagate([1.0, 2.0, 3.0], [0.1, 0.1, 0.1], [[1.0]]));
check($e->kind === ErrorKind::Length && $e->argument === 'correlation', 'length of the matrix');

$e = caught(fn () => Circuits::nearestESeries(100.0, 'E13'));
check($e->kind === ErrorKind::Invalid && $e->argument === 'series', 'unknown series');
$e = caught(fn () => Circuits::resistorFromColors(['brown', 'pink', 'red', 'gold']));
check($e->kind === ErrorKind::Invalid, 'unknown colour');

$e = caught(fn () => Circuits::bandwidthHzU(new Measured(-1.0, 0.0), new Measured(5.0, 0.1)));
check($e->kind === ErrorKind::Invalid, 'invalid Measured');

// After an error the next call works.
check(abs(Circuits::rcCutoffHz(10000.0, 1e-8) - 1591.5494309189535) < 1e-9, 'a call after an error');
echo "errors_test ok\n";
