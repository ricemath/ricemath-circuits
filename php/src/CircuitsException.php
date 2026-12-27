<?php

declare(strict_types=1);

namespace RiceMath\Circuits;

/** The only exception of the package. It has the fields of the error detail of the C library. */
final class CircuitsException extends \RuntimeException
{
    public function __construct(
        public readonly ErrorKind $kind,
        public readonly string $argument,
        public readonly string $reason,
    ) {
        parent::__construct($kind->name . ' ' . $argument . ' ' . $reason);
    }
}
