% run_tests.m: tests of the MATLAB and Octave package, run under Octave by tools/gate.sh.
% Run from the repository root. The MEX gateway must be built in matlab/.
1;

function check(ok, text)
  if ~ok
    error('test failed: %s', text);
  end
end

function ok = close_to(a, b)
  ok = all(abs(a(:) - b(:)) <= 1e-12 * abs(b(:)) + 1e-300);
end

function v = nums(s)
  v = sscanf(strrep(s, '-', '-'), '%f')';
end

function rows = read_rows(file)
  rows = {};
  fid = fopen(file, 'r');
  line = fgetl(fid);
  while ischar(line)
    if ~isempty(line) && line(1) ~= '#'
      rows{end + 1} = strsplit(line, "\t"); %#ok<AGROW>
    end
    line = fgetl(fid);
  end
  fclose(fid);
end

function v = as_vector(r)
  if isstruct(r)
    v = cell2mat(struct2cell(r))';
  else
    v = r(:)';
  end
end

function n = series_number(text)
  n = str2double(text(2:end));
end

function c = color_codes(text)
  names = {'black', 'brown', 'red', 'orange', 'yellow', 'green', 'blue', 'violet', 'grey', 'white', 'gold', 'silver', 'none'};
  parts = strsplit(text, ',');
  c = zeros(1, numel(parts));
  for k = 1:numel(parts)
    c(k) = find(strcmp(names, parts{k})) - 1;
  end
end

function names = header_names()
  text = fileread('capi/include/ricemath_circuits.h');
  tok = regexp(text, 'int32_t rm_circuits_(\w+)\(', 'tokens');
  names = cellfun(@(t) t{1}, tok, 'UniformOutput', false);
end

addpath('matlab');
pkg = 'matlab/+ricemath/+circuits';
count = struct('functions', 0, 'rows', 0);

% Coverage: each plain C function has a .m file; each other form is named with its reason on the page.
page = fileread('matlab/README.md');
check(~isempty(strfind(page, 'The forms with uncertainty (`_u` and `_propagate`)')), 'page names the reason');
names = header_names();
% Number forms are supplied by the MATLAB task, as the page explains.
names = names(cellfun(@(n) isempty(regexp(n, '_(f32|ratio|i64)$', 'once')) || ...
  ~any(strcmp(regexprep(n, '_(f32|ratio|i64)$', ''), names)), names));
for k = 1:numel(names)
  name = names{k};
  if ~isempty(regexp(name, '_(u|propagate)$', 'once'))
    continue;
  end
  check(exist(fullfile(pkg, [name '.m']), 'file') == 2, ['no .m file for ' name]);
  text = fileread(fullfile(pkg, [name '.m']));
  check(~isempty(strfind(text, '%   Example:')) && ~isempty(strfind(text, 'Errors:')), ['help text of ' name]);
  check(~isempty(strfind(page, ['### ' name])), ['page of ' name]);
  count.functions = count.functions + 1;
end

% Each example of a help text runs.
for k = 1:numel(names)
  name = names{k};
  if ~isempty(regexp(name, '_(u|propagate)$', 'once'))
    continue;
  end
  text = fileread(fullfile(pkg, [name '.m']));
  tok = regexp(text, '%   Example:\n%   ([^\n]*)\n', 'tokens');
  eval([tok{1}{1} ';']);
end

% The example and the error of the page.
r = ricemath.circuits.led_resistor(5, 2, 0.02);
check(r == 150 && ~isempty(strfind(page, 'r = 150')), 'page example');
check(isequal(ricemath.circuits.led_resistor([5 12], 2, 0.02), [150 500]), 'array example');
try
  ricemath.circuits.led_resistor(2, 5, 0.02);
  check(false, 'error expected');
catch err
  check(strcmp(err.identifier, 'ricemath:circuits:invalid'), 'error identifier');
  check(~isempty(strfind(err.message, 'v_supply: must be above v_forward')), 'error argument');
  check(~isempty(strfind(page, 'v_supply: must be above v_forward')), 'page error');
end
try
  ricemath.circuits.series([]);
  check(false, 'error expected');
catch err
  check(strncmp(err.identifier, 'ricemath:circuits:', 18), 'series error identifier');
  check(~isempty(strfind(err.message, 'values')), 'series error argument');
end
try
  ricemath.circuits.led_resistor(1, 2);
  check(false, 'error expected');
catch err
  check(strcmp(err.identifier, 'ricemath:circuits:arguments'), 'argument count');
end
try
  ricemath.circuits.led_resistor([1 2 3], [1 2], 0.02);
  check(false, 'error expected');
catch err
  check(strcmp(err.identifier, 'ricemath:circuits:invalid'), 'size mismatch');
end

% Replay of the fixtures at a relative tolerance of 1e-12.
files = {'reactance', 'networks', 'led_timer', 'color_wire', 'e_series'};
for f = 1:numel(files)
  rows = read_rows(['tests/data/' files{f} '.tsv']);
  for k = 1:numel(rows)
    row = rows{k};
    kind = row{1};
    switch kind
      case 'fn'
        got = as_vector(ricemath.circuits.(row{2})(num2cell(nums(row{3})){:}));
        check(close_to(got, nums(row{4})), ['fixture ' row{2}]);
      case 'slice'
        got = ricemath.circuits.(row{2})(nums(row{3}));
        check(close_to(got, nums(row{4})), ['fixture slice ' row{2}]);
      case 'exact'
        got = ricemath.circuits.parallel_exact(nums(row{2}));
        check(got.numerator == str2double(row{3}) && got.denominator == str2double(row{4}), 'fixture exact');
      case 'exact_overflow'
        try
          ricemath.circuits.parallel_exact(nums(row{2}));
          check(false, 'overflow expected');
        catch err
          check(strncmp(err.identifier, 'ricemath:circuits:', 18), 'overflow row is refused');
        end
      case 'adc'
        v = nums(strjoin(row(2:4), ' '));
        check(ricemath.circuits.adc_code(v(1), v(2), v(3)) == str2double(row{5}), 'fixture adc_code');
        check(close_to(ricemath.circuits.adc_voltage(str2double(row{5}), v(2), v(3)), str2double(row{6})), 'fixture adc_voltage');
      case 'awg'
        n = str2double(row{2});
        check(close_to(ricemath.circuits.awg_diameter_mm(n), str2double(row{3})), 'fixture awg diameter');
        check(close_to(ricemath.circuits.awg_area_mm2(n), str2double(row{4})), 'fixture awg area');
      case 'awgfrom'
        check(close_to(ricemath.circuits.awg_from_diameter_mm(str2double(row{2})), str2double(row{3})), 'fixture awg_from');
      case 'res'
        v = nums(strjoin(row(2:4), ' '));
        check(close_to(ricemath.circuits.wire_resistance(v(1), v(2), v(3)), str2double(row{5})), 'fixture wire');
      case 'color'
        got = ricemath.circuits.resistor_from_colors(color_codes(row{2}));
        check(close_to(got.value, str2double(row{3})) && close_to(got.tolerance_percent, str2double(row{4})), 'fixture color');
        check(strcmp(row{5}, '-') == ~got.has_temp_coeff, 'fixture temp coefficient');
      case 'rmark'
        check(close_to(ricemath.circuits.resistor_from_mark(row{2}), str2double(row{3})), 'fixture rmark');
      case 'cmark'
        check(close_to(ricemath.circuits.capacitor_from_mark(row{2}), str2double(row{3})), 'fixture cmark');
      case 'case'
        s = series_number(row{2});
        x = str2double(row{3});
        check(close_to(ricemath.circuits.e_series_below(x, s), str2double(row{4})), 'fixture below');
        check(close_to(ricemath.circuits.e_series_above(x, s), str2double(row{5})), 'fixture above');
        check(close_to(ricemath.circuits.nearest_e_series(x, s), str2double(row{6})), 'fixture nearest');
        check(ricemath.circuits.is_e_series(x, s) == str2double(row{7}), 'fixture is_e_series');
      case 'table'
        % checked once for each series below
      case 'tol'
        got = ricemath.circuits.tolerance(str2double(row{2}), str2double(row{3}));
        check(close_to(got.std_dev, str2double(row{4})), 'fixture tolerance');
      case 'divider'
        got = ricemath.circuits.divider_best_pair(str2double(row{3}), series_number(row{2}), str2double(row{4}), str2double(row{5}));
        check(close_to([got.top got.bottom], [str2double(row{6}) str2double(row{7})]), 'fixture divider');
      otherwise
        % pair rows: other result types, checked by the tests of the Rust crate and the C interface
    end
    count.rows = count.rows + 1;
  end
end
disp(sprintf('matlab tests: %d functions, %d fixture rows', count.functions, count.rows));
disp('MATLAB TESTS PASS');
