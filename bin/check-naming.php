<?php
/**
 * Kiểm tra đặt tên và ranh giới module. Không cần database hay Phalcon.
 * Mã thoát: 0 = đạt, 1 = có lỗi.
 */
declare(strict_types=1);
require __DIR__ . '/_common.php';

const TABLE_PATTERN = '/^[a-z]{3}\d{3}_[a-z][a-z0-9]*(_[a-z0-9]+)*$/';
const HOOKS = ['search', 'import', 'export', 'jobs', 'health', 'ai', 'api'];
const LAYER_ALLOWS = [
    'core' => ['core'],
    'shared' => ['core', 'shared'],
    'business' => ['core', 'shared', 'business'],
    'public' => ['core'],
];

$errors = [];
$fail = function (string $where, string $message) use (&$errors): void {
    $errors[] = "$where: $message";
};

$groups = module_groups();
$registry = module_registry();
$layerOf = fn (string $code): ?string => $groups[substr($code, 0, 3)]['layer'] ?? null;

foreach ($groups as $code => $group) {
    if (!preg_match('/^[a-z]{3}$/', (string) $code) || !isset(LAYER_ALLOWS[$group['layer']])) {
        $fail('config/module-groups.csv', "nhóm '$code' sai mã hoặc sai tầng");
    }
}
foreach ($registry as $code => $module) {
    if (!preg_match('/^[a-z]{3}\d{3}$/', $code) || $layerOf($code) === null) {
        $fail('config/module-registry.csv', "mã '$code' sai mẫu hoặc nhóm chưa khai báo");
    }
    if (!in_array($module['phase'] ?? '', ['basic', 'advanced'], true)) {
        $fail('config/module-registry.csv', "$code: cột phase phải là basic hoặc advanced");
    }
    if (!in_array($module['status'], ['planned', 'dev', 'active', 'retired'], true)) {
        $fail('config/module-registry.csv', "$code: trạng thái '{$module['status']}' không hợp lệ");
    }
}

$requires = [];
foreach (module_dirs() as $code => $dir) {
    $where = relative_path($dir);
    $expected = ucfirst(substr($code, 0, 3)) . '/' . ucfirst($code);
    if (basename(dirname($dir)) . '/' . basename($dir) !== $expected) {
        $fail($where, "thư mục phải là app/Modules/$expected (đúng hoa thường)");
    }
    if (!isset($registry[$code])) {
        $fail($where, "mã '$code' chưa có trong config/module-registry.csv");
        continue;
    }
    if ($registry[$code]['status'] === 'retired') {
        $fail($where, "mã '$code' đã ngừng dùng");
    }

    $manifest = is_file("$dir/module.json") ? json_decode(file_get_contents("$dir/module.json"), true) : null;
    if (!is_array($manifest) || ($manifest['code'] ?? '') !== $code) {
        $fail("$where/module.json", 'thiếu, sai JSON hoặc sai "code"');
        $manifest = [];
    }
    $requires[$code] = $manifest['requires'] ?? [];
    foreach ($requires[$code] as $target) {
        if (!isset($registry[$target])) {
            $fail("$where/module.json", "requires '$target' chưa đăng ký");
        } elseif (!in_array($layerOf($target), LAYER_ALLOWS[$layerOf($code)], true)) {
            $fail("$where/module.json", "tầng {$layerOf($code)} không được phụ thuộc '$target' (tầng {$layerOf($target)})");
        }
    }

    foreach ($manifest['hooks'] ?? [] as $hook => $class) {
        if (!in_array($hook, HOOKS, true)) {
            $fail("$where/module.json", "hook '$hook' không hợp lệ");
        } elseif (!is_file("$dir/$class.php")) {
            $fail("$where/module.json", "hook '$hook': không tìm thấy $class.php");
        }
    }

    foreach (glob("$dir/migrations/*.sql") as $file) {
        check_sql($file, $code, $groups, $fail, MIGRATION_PATTERN, 'YYYYMMDD_NN');
    }
    foreach (glob("$dir/Seeds/*.sql") as $file) {
        check_sql($file, $code, $groups, $fail, SEED_PATTERN, 'NN');
    }
    $files = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS));
    foreach ($files as $file) {
        if ($file->getExtension() === 'php') {
            check_php($file->getPathname(), $code, $requires[$code], $fail);
        }
    }
}
check_cycles($requires, $fail);

if ($errors) {
    echo "CÓ " . count($errors) . " LỖI\n - " . implode("\n - ", $errors) . "\n";
    exit(1);
}
echo 'ĐẠT: ' . count($groups) . ' nhóm, ' . count($registry) . ' mã đăng ký, ' . count($requires) . " module đã có code\n";
exit(0);

function check_sql(string $file, string $code, array $groups, callable $fail, string $pattern, string $format): void
{
    $where = relative_path($file);
    if (!preg_match($pattern, basename($file), $m) || $m[1] !== $code) {
        $fail($where, "tên file phải là {$code}_{$format}_mo_ta.sql");
    }
    $sql = preg_replace(['#/\*.*?\*/#s', '/^\s*(--|#).*$/m', '/\s--\s.*$/m'], '', file_get_contents($file));
    $sql = str_replace('`', '', $sql);
    if (preg_match('/^\s*DELIMITER\b/mi', $sql)) {
        $fail($where, 'không dùng DELIMITER');
    }
    // Bỏ nội dung chuỗi để chữ trong COMMENT hay dữ liệu không bị hiểu nhầm là lệnh.
    $sql = preg_replace("/'(?:[^'\\\\]|\\\\.|'')*'/s", "''", $sql);
    if (preg_match('/\bapp6(_web)?\./i', $sql)) {
        $fail($where, 'viết cứng tên database, hãy dùng {{db.main}} hoặc {{db.web}}');
    }

    $name = '((?:\{\{db\.\w+\}\}\.)?\w+)';
    preg_match_all("/\\bCREATE\\s+(?:OR\\s+REPLACE\\s+)?(?:TEMPORARY\\s+)?(?:TABLE|VIEW)\\s+(?:IF\\s+NOT\\s+EXISTS\\s+)?$name/i", $sql, $created);
    foreach ($created[1] as $table) {
        $table = preg_replace('/^.*\./', '', $table);
        if (!preg_match(TABLE_PATTERN, $table) || strlen($table) > 40) {
            $fail($where, "tên bảng '$table' sai mẫu hoặc dài quá 40 ký tự");
        }
    }

    $writes = '/\b(?:CREATE\s+(?:OR\s+REPLACE\s+)?(?:TEMPORARY\s+)?(?:TABLE|VIEW)(?:\s+IF\s+NOT\s+EXISTS)?|ALTER\s+TABLE|DROP\s+(?:TABLE|VIEW)(?:\s+IF\s+EXISTS)?|TRUNCATE(?:\s+TABLE)?|RENAME\s+TABLE|(?:INSERT|REPLACE)(?:\s+IGNORE)?\s+INTO|DELETE\s+FROM|(?<!ON )(?<!KEY )(?<!BEFORE )(?<!AFTER )UPDATE)\s+' . $name . '/i';
    preg_match_all($writes, $sql, $written);
    foreach (array_unique($written[1]) as $table) {
        $table = preg_replace('/^.*\./', '', $table);
        if (!str_starts_with($table, $code . '_')) {
            $fail($where, "ghi vào '$table' không thuộc module $code");
        }
    }

    // Khóa ngoại: xét theo từng câu lệnh để biết bảng chứa nó.
    foreach (explode(';', $sql) as $statement) {
        if (!preg_match("/\\b(?:CREATE|ALTER)\\s+TABLE\\s+(?:IF\\s+NOT\\s+EXISTS\\s+)?$name/i", $statement, $owner)) {
            continue;
        }
        preg_match_all("/(?:CONSTRAINT\\s+(\\w+)\\s+)?FOREIGN\\s+KEY\\s*(?:\\w+\\s*)?\\(\\s*(\\w+)[^)]*\\)\\s*REFERENCES\\s+$name/i", $statement, $keys, PREG_SET_ORDER);
        foreach ($keys as [, $constraint, $column, $target]) {
            $wanted = "fk_{$owner[1]}_$column";
            if ($constraint !== $wanted || strlen($wanted) > 64) {
                $fail($where, "khóa ngoại phải tên '$wanted' (tối đa 64 ký tự)");
            }
            $sameModule = str_starts_with($target, $code . '_');
            $isWeb = ($groups[substr($code, 0, 3)]['db'] ?? '') !== 'main';
            if (!$sameModule && ($isWeb || !in_array(substr($target, 0, 3), ['sys', 'mdm', 'fil'], true))) {
                $fail($where, "khóa ngoại không được trỏ tới '$target'");
            }
        }
    }
}

function check_php(string $file, string $code, array $requires, callable $fail): void
{
    $where = relative_path($file);
    $php = file_get_contents($file);
    if (preg_match_all('/setSource\(\s*[\'"](\w+)[\'"]/', $php, $m)) {
        foreach ($m[1] as $table) {
            if (!str_starts_with($table, $code . '_')) {
                $fail($where, "Model ánh xạ bảng '$table' của module khác");
            }
        }
    }
    preg_match_all('/App6\\\\Modules\\\\\w+\\\\(\w+)(?:\\\\(\w+))?/', $php, $m, PREG_SET_ORDER);
    foreach ($m as $match) {
        $target = strtolower($match[1]);
        if ($target === $code) {
            continue;
        }
        if (($match[2] ?? '') !== 'Contracts') {
            $fail($where, "chỉ được dùng Contracts của $target");
        }
        if (!in_array($target, $requires, true)) {
            $fail($where, "dùng $target nhưng chưa khai báo trong requires");
        }
    }
}

function check_cycles(array $requires, callable $fail): void
{
    $state = [];
    $visit = function (string $code, array $path) use (&$visit, &$state, $requires, $fail): void {
        $path[] = $code;
        if (($state[$code] ?? '') === 'open') {
            $fail('module.json', 'phụ thuộc vòng: ' . implode(' → ', array_slice($path, (int) array_search($code, $path, true))));
            return;
        }
        if (isset($state[$code])) {
            return;
        }
        $state[$code] = 'open';
        foreach ($requires[$code] ?? [] as $next) {
            $visit($next, $path);
        }
        $state[$code] = 'done';
    };
    foreach (array_keys($requires) as $code) {
        $visit($code, []);
    }
}
