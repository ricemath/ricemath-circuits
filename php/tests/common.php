<?php

declare(strict_types=1);

// Shared code of the tests: the root of the repository, the check function and an error handler
// that turns each PHP message (notice, warning, deprecation) into a failure.

error_reporting(E_ALL);
set_error_handler(static function (int $level, string $message, string $file, int $line): bool {
    throw new ErrorException($message, 0, $level, $file, $line);
});

require_once dirname(__DIR__) . '/src/autoload.php';

/** Return the root of the repository. */
function root(): string
{
    return dirname(__DIR__, 2);
}

/** Fail the test with a message when the condition is false. */
function check(bool $ok, string $what): void
{
    if (!$ok) {
        fwrite(STDERR, "FAIL: $what\n");
        exit(1);
    }
}

/** Return the names of the C functions in the header, read when the test runs. */
function headerFunctions(): array
{
    $header = file_get_contents(root() . '/capi/include/ricemath_circuits.h');
    preg_match_all('/^int32_t rm_circuits_(\w+)\(/m', (string) $header, $found);
    return $found[1];
}

/** Return the lowerCamelCase name of a snake_case name. */
function camel(string $snake): string
{
    $parts = explode('_', $snake);
    return array_shift($parts) . implode('', array_map('ucfirst', $parts));
}
