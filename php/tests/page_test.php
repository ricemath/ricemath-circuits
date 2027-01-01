<?php

declare(strict_types=1);

// The page php/README.md: no line "in preparation", every function in the table, and the example
// of the page runs and gives the output of the page.

require __DIR__ . '/common.php';

$page = (string) file_get_contents(dirname(__DIR__) . '/README.md');
check(!str_contains($page, 'package: in preparation'), 'the page still has the line "in preparation"');
foreach (['Maven Central', 'Packagist', 'NuGet', 'composer require ricemath/'] as $text) {
    check(!str_contains($page, $text), "the page says: $text");
}
check(str_contains($page, '## Release notes') && str_contains($page, '## Functions'), 'sections');
$names = headerFunctions();
foreach ($names as $name) {
    // The forms of this language come with its own task; the plain function must exist.
    if (preg_match('/^(\w+)_(?:f32|ratio|i64)$/', $name, $base) === 1
        && in_array($base[1], $names, true)) {
        continue;
    }
    check(str_contains($page, '`' . camel($name) . '`'), 'the page does not list ' . camel($name));
}

check(preg_match('/## Example\n\n```php\n(.*?)```\n\nOutput:\n\n```text\n(.*?)```/s', $page, $m) === 1, 'example');
$out = dirname(__DIR__, 2) . '/target/php';
if (!is_dir($out)) {
    mkdir($out, 0o755, true);
}
file_put_contents($out . '/example.php', $m[1]);
$command = 'cd ' . escapeshellarg(root()) . ' && ' . escapeshellarg(PHP_BINARY)
    . ' -d ffi.enable=1 -d error_reporting=-1 target/php/example.php 2>&1';
$got = (string) shell_exec($command);
check($got === $m[2], "the example output differs:\n$got---\n$m[2]");
echo "page_test ok\n";
