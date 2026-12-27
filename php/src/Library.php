<?php

declare(strict_types=1);

namespace RiceMath\Circuits;

/** Loads the C library once. */
final class Library
{
    private static ?\FFI $ffi = null;

    /** Return the FFI object of the C library. */
    public static function ffi(): \FFI
    {
        if (self::$ffi === null) {
            self::$ffi = self::load();
        }
        return self::$ffi;
    }

    /** Forget the loaded library (used by the loader test). */
    public static function reset(): void
    {
        self::$ffi = null;
    }

    /** @return string the file name of the library on this system */
    public static function fileName(): string
    {
        return match (PHP_OS_FAMILY) {
            'Darwin' => 'libricemath_circuits_capi.dylib',
            'Windows' => 'ricemath_circuits_capi.dll',
            default => 'libricemath_circuits_capi.so',
        };
    }

    private static function load(): \FFI
    {
        if (!extension_loaded('ffi')) {
            throw new CircuitsException(ErrorKind::Library, 'ffi', 'the PHP extension ffi is not loaded');
        }
        $declarations = (string) file_get_contents(__DIR__ . '/declarations.h');
        $name = self::fileName();
        $candidates = [];
        $env = getenv('RICEMATH_CIRCUITS_LIB');
        if ($env !== false && $env !== '') {
            $candidates[] = ['the environment variable RICEMATH_CIRCUITS_LIB', $env];
        }
        $candidates[] = ['the folder php/lib', dirname(__DIR__) . '/lib/' . $name];
        $candidates[] = ['the system library search', $name];
        $tried = [];
        foreach ($candidates as [$where, $file]) {
            try {
                if ($where !== 'the system library search' && !is_file($file)) {
                    throw new \RuntimeException('no such file');
                }
                return \FFI::cdef($declarations, $file);
            } catch (\Throwable $error) {
                $tried[] = $where . ' (' . $file . '): ' . $error->getMessage();
            }
        }
        throw new CircuitsException(
            ErrorKind::Library,
            'RICEMATH_CIRCUITS_LIB',
            'the C library was not found; tried ' . implode('; ', $tried),
        );
    }
}
