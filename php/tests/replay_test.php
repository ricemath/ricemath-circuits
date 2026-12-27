<?php

declare(strict_types=1);

// Replays the fixtures of tests/data at the tolerance of the Java test (1e-12, relative).

require __DIR__ . '/common.php';

use RiceMath\Circuits\Circuits;
use RiceMath\Circuits\ESeries;
use RiceMath\Circuits\Table;

const TOLERANCE = 1e-12;

function nums(string $text): array
{
    return array_map('floatval', preg_split('/\s+/', trim($text)));
}

function flat(mixed $value, array &$out): void
{
    if (is_int($value) || is_float($value)) {
        $out[] = (float) $value;
    } elseif (is_array($value)) {
        foreach ($value as $item) {
            flat($item, $out);
        }
    } elseif (is_object($value) && !($value instanceof UnitEnum)) {
        foreach (get_object_vars($value) as $item) {
            flat($item, $out);
        }
    }
}

function close(float $got, float $want, string $what): void
{
    $scale = max(abs($want), PHP_FLOAT_MIN);
    check(abs($got - $want) <= TOLERANCE * $scale, "$what: got $got, want $want");
}

$numeric = ['f64', 'i32', 'u32', 'usize', 'u64'];
$table = Table::all();
$replayed = [];
$other = 0;
$files = glob(root() . '/tests/data/*.tsv');
check($files !== [] && $files !== false, 'no replay data in tests/data');
foreach ($files as $file) {
    foreach (file($file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
        if (str_starts_with($line, '#')) {
            continue;
        }
        $f = explode("\t", $line);
        switch ($f[0]) {
            case 'fn':
                $name = camel($f[1]);
                $in = nums($f[2]);
                $args = $table[$name]['args'] ?? null;
                if ($args === null || count($args) !== count($in)
                    || array_diff(array_column($args, 't'), $numeric) !== []) {
                    break;
                }
                $call = [];
                foreach ($args as $i => $arg) {
                    $call[] = $arg['t'] === 'f64' ? $in[$i] : (int) $in[$i];
                }
                $got = [];
                flat(Circuits::$name(...$call), $got);
                $want = nums($f[3]);
                check(count($got) === count($want), "$f[1]: output count " . count($got) . ' and ' . count($want));
                foreach ($want as $i => $w) {
                    close($got[$i], $w, "$f[1] output $i");
                }
                $replayed[$f[1]] = true;
                break;
            case 'exact':
                $values = array_map('intval', preg_split('/\s+/', trim($f[1])));
                $r = Circuits::parallelExact($values);
                check($r->numerator === $f[2] && $r->denominator === $f[3], "exact $f[1]");
                $replayed['parallel_exact'] = true;
                $other++;
                break;
            case 'slice':
                if ($f[1] === 'series' || $f[1] === 'parallel') {
                    $got = Circuits::{$f[1]}(nums($f[2]));
                    close($got, (float) $f[3], "slice $f[1]");
                    $replayed[$f[1]] = true;
                    $other++;
                }
                break;
            case 'divider':
                $p = Circuits::dividerBestPair((float) $f[2], ESeries::fromName($f[1]), (float) $f[3], (float) $f[4]);
                check($p->first === (float) $f[5] && $p->second === (float) $f[6], "divider $f[1] $f[2]");
                $replayed['divider_best_pair'] = true;
                $other++;
                break;
            case 'pair':
                if (in_array($f[3], ['single', 'series', 'parallel'], true)) {
                    $p = Circuits::resistorBestPair((float) $f[2], ESeries::fromName($f[1]));
                    check(strcasecmp($p->kind->name, $f[3]) === 0, "pair kind $f[2]");
                    $replayed['resistor_best_pair'] = true;
                    $other++;
                }
                break;
            default:
                break;
        }
    }
}
$count = count($replayed);
check($count >= 40, "only $count functions had replay data");
check($other >= 50, "only $other other fixture rows replayed");
foreach (headerFunctions() as $name) {
    if (!isset($replayed[$name])) {
        echo "no replay data: $name (no row for this function in tests/data; the C library tests cover it)\n";
    }
}
echo "float: the data has no float rows and the library has no float form, so only double is replayed\n";
echo "replay_test ok: $count functions and $other other rows at the tolerance 1e-12\n";
