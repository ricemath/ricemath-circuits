<?php

declare(strict_types=1);

namespace RiceMath\Circuits;

/** The generic call of a C function. It uses the table of Table.php. */
final class Native
{
    private const STRUCTS = [
        'measured' => 'rm_circuits_measured_t',
        'uncertain' => 'rm_circuits_uncertain_t',
        'astable' => 'rm_circuits_astable555_t',
        'ledchoice' => 'rm_circuits_led_resistor_choice_t',
        'dividerchoice' => 'rm_circuits_divider_choice_t',
        'wiredrop' => 'rm_circuits_wire_voltage_drop_t',
        'impedance' => 'rm_circuits_impedance_t',
        'pair' => 'rm_circuits_pair_t',
        'rcolors' => 'rm_circuits_resistor_colors_t',
    ];
    private const SCALARS = [
        'f64' => 'double', 'u32' => 'uint32_t', 'i32' => 'int32_t', 'u64' => 'uint64_t', 'bool' => 'int32_t',
    ];
    private const ARRAYS = ['f64s' => 'double', 'u64s' => 'uint64_t', 'colors' => 'int32_t', 'text' => 'uint8_t'];
    private const MAX_SERIES_VALUES = 256;

    /** @var array<string, array<string, mixed>>|null */
    private static ?array $table = null;

    /**
     * Call one function.
     *
     * @param list<mixed> $args the PHP arguments, in the order of the PHP method
     */
    public static function call(string $name, array $args): mixed
    {
        self::$table ??= Table::all();
        $sig = self::$table[$name];
        $ffi = Library::ffi();
        $named = [];
        $cargs = [];
        $position = 0;
        foreach ($sig['args'] as $arg) {
            $type = $arg['t'];
            $take = $type === 'group' ? 3 : 1;
            $given = array_slice($args, $position, $take);
            $position += $take;
            $named[$arg['n']] = $given[0];
            array_push($cargs, ...self::input($ffi, $arg, $given));
        }
        $outs = [];
        foreach ($sig['outs'] as $out) {
            $count = $out['count'] ?? 1;
            $count = is_string($count) ? (int) $named[$count] : $count;
            $outs[] = [$out['t'], $count, self::allocate($ffi, $out['t'], $count)];
            array_push($cargs, ...self::outputArguments($outs[array_key_last($outs)]));
        }
        $detail = $ffi->new('rm_circuits_detail_t');
        $cargs[] = \FFI::addr($detail);
        $status = $ffi->{$sig['sym']}(...$cargs);
        if ($status !== 0) {
            throw new CircuitsException(
                ErrorKind::tryFrom($status) ?? ErrorKind::Internal,
                \FFI::string($detail->argument),
                \FFI::string($detail->reason),
            );
        }
        return self::result($name, $outs);
    }

    /**
     * @param array<string, mixed> $arg
     * @param list<mixed> $given
     * @return list<mixed>
     */
    private static function input(\FFI $ffi, array $arg, array $given): array
    {
        $type = $arg['t'];
        $value = $given[0];
        if ($type === 'group') {
            return self::group($ffi, (int) $arg['count'], $given);
        }
        if ($type === 'measured') {
            return [self::measured($ffi, $value)];
        }
        if ($type === 'series') {
            return [($value instanceof ESeries ? $value : ESeries::fromName((string) $value))->value];
        }
        if ($type === 'f64') {
            return [(float) $value];
        }
        if (isset(self::ARRAYS[$type]) || $type === 'measureds') {
            return self::sequence($ffi, $type, $value);
        }
        return [(int) $value];
    }

    private static function measured(\FFI $ffi, Measured $value): \FFI\CData
    {
        $cdata = $ffi->new('rm_circuits_measured_t');
        $cdata->value = $value->value;
        $cdata->std_dev = $value->stdDev;
        return $cdata;
    }

    /** @return list<mixed> pointer and length */
    private static function sequence(\FFI $ffi, string $type, mixed $value): array
    {
        if ($type === 'text') {
            $bytes = (string) $value;
            $buffer = $ffi->new('uint8_t[' . max(1, strlen($bytes)) . ']');
            \FFI::memcpy($buffer, $bytes, strlen($bytes));
            return [$buffer, strlen($bytes)];
        }
        $items = array_values($value);
        $ctype = self::ARRAYS[$type] ?? 'rm_circuits_measured_t';
        $buffer = $ffi->new($ctype . '[' . max(1, count($items)) . ']');
        foreach ($items as $index => $item) {
            $buffer[$index] = match ($type) {
                'f64s' => (float) $item,
                'colors' => $item instanceof Color ? $item->value : Color::fromName((string) $item)->value,
                'measureds' => self::copyMeasured($item, $buffer[$index]),
                default => (int) $item,
            };
        }
        return [$buffer, count($items)];
    }

    private static function copyMeasured(Measured $item, \FFI\CData $slot): \FFI\CData
    {
        $slot->value = $item->value;
        $slot->std_dev = $item->stdDev;
        return $slot;
    }

    /**
     * @param list<mixed> $given values, standard deviations, correlation
     * @return list<mixed>
     */
    private static function group(\FFI $ffi, int $count, array $given): array
    {
        [$values, $stdDevs, $correlation] = $given;
        foreach ([$values, $stdDevs] as $list) {
            if (count($list) !== $count) {
                throw new CircuitsException(ErrorKind::Length, 'values', 'expected ' . $count . ' numbers');
            }
        }
        $flat = [];
        foreach ($correlation ?? [] as $row) {
            foreach (is_array($row) ? $row : [$row] as $cell) {
                $flat[] = (float) $cell;
            }
        }
        if ($correlation !== null && count($flat) !== $count * $count) {
            throw new CircuitsException(ErrorKind::Length, 'correlation', 'expected ' . $count * $count . ' numbers');
        }
        $pointers = [];
        foreach ([$values, $stdDevs, $correlation === null ? null : $flat] as $list) {
            if ($list === null) {
                $pointers[] = null;
                continue;
            }
            $buffer = $ffi->new('double[' . max(1, count($list)) . ']');
            foreach (array_values($list) as $index => $number) {
                $buffer[$index] = (float) $number;
            }
            $pointers[] = $buffer;
        }
        return $pointers;
    }

    private static function allocate(\FFI $ffi, string $type, int $count): \FFI\CData
    {
        return match (true) {
            isset(self::SCALARS[$type]) => $ffi->new(self::SCALARS[$type] . '[1]'),
            isset(self::STRUCTS[$type]) => $ffi->new(self::STRUCTS[$type] . '[1]'),
            $type === 'uncertains' => $ffi->new('rm_circuits_uncertain_t[' . max(1, $count) . ']'),
            $type === 'f64sOut' => $ffi->new('double[' . max(1, $count) . ']'),
            $type === 'colors' => $ffi->new('int32_t[' . max(1, $count) . ']'),
            default => $ffi->new('uint16_t[' . self::MAX_SERIES_VALUES . ']'),
        };
    }

    /**
     * @param array{0: string, 1: int, 2: \FFI\CData} $out
     * @return list<mixed>
     */
    private static function outputArguments(array $out): array
    {
        if ($out[0] !== 'u16s') {
            return [$out[2]];
        }
        $ffi = Library::ffi();
        $needed = $ffi->new('size_t[1]');
        return [$out[2], self::MAX_SERIES_VALUES, $needed];
    }

    /**
     * @param list<array{0: string, 1: int, 2: \FFI\CData}> $outs
     */
    private static function result(string $name, array $outs): mixed
    {
        $values = array_map(static fn(array $out): mixed => self::convert($out[0], $out[1], $out[2]), $outs);
        if (str_ends_with($name, 'Propagate')) {
            return new Propagated($values[0], $values[1]);
        }
        if ($name === 'parallelExact') {
            return new Fraction(sprintf('%u', $values[0]), sprintf('%u', $values[1]));
        }
        return count($values) === 1 ? $values[0] : new PartPair($values[0], $values[1]);
    }

    private static function convert(string $type, int $count, \FFI\CData $cdata): mixed
    {
        switch ($type) {
            case 'f64':
                return $cdata[0];
            case 'u32':
            case 'i32':
            case 'u64':
                return (int) $cdata[0];
            case 'bool':
                return $cdata[0] !== 0;
            case 'f64sOut':
                return self::list($cdata, $count, static fn(mixed $x): float => (float) $x);
            case 'colors':
                return self::list($cdata, $count, static fn(mixed $x): Color => Color::from((int) $x));
            case 'u16s':
                return self::seriesValues($cdata);
            case 'uncertains':
                return self::list($cdata, $count, null, 'uncertain');
            default:
                return self::struct($type, $cdata[0]);
        }
    }

    /** @return list<mixed> */
    private static function list(\FFI\CData $cdata, int $count, ?callable $map, ?string $struct = null): array
    {
        $out = [];
        for ($index = 0; $index < $count; $index++) {
            $out[] = $struct !== null ? self::struct($struct, $cdata[$index]) : $map($cdata[$index]);
        }
        return $out;
    }

    /** @return list<int> the values of a series (the library gives them in the first slots) */
    private static function seriesValues(\FFI\CData $cdata): array
    {
        $out = [];
        for ($index = 0; $index < self::MAX_SERIES_VALUES; $index++) {
            if ($cdata[$index] === 0) {
                break;
            }
            $out[] = $cdata[$index];
        }
        return $out;
    }

    private static function struct(string $type, \FFI\CData $s): object
    {
        return match ($type) {
            'measured' => new Measured($s->value, $s->std_dev),
            'uncertain' => new Uncertain($s->value, $s->std_dev, Warning::from($s->warning)),
            'astable' => new Astable555($s->time_high_s, $s->time_low_s, $s->period_s, $s->frequency_hz, $s->duty),
            'ledchoice' => new LedResistorChoice(
                $s->exact_ohm, $s->resistor_ohm, $s->real_current_a, $s->resistor_power_w,
                $s->led_power_w, $s->supply_power_w, $s->efficiency,
            ),
            'dividerchoice' => new DividerChoice(
                $s->r_top, $s->r_bottom, $s->real_v_out, $s->error_percent, $s->current_a,
                $s->power_top_w, $s->power_bottom_w, $s->source_resistance_ohm,
            ),
            'wiredrop' => new WireVoltageDrop(
                $s->resistance_ohm, $s->drop_v, $s->drop_percent, $s->load_voltage_v, $s->loss_w,
            ),
            'impedance' => new Impedance($s->real, $s->imag, $s->magnitude, $s->phase_rad),
            'pair' => new ResistorPair(PairKind::from($s->kind), $s->first, $s->second, $s->value),
            default => new ResistorColors(
                $s->value, $s->tolerance_percent, $s->has_temp_coeff !== 0 ? $s->temp_coeff_ppm : null,
            ),
        };
    }
}
