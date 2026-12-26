<?php
/** php bin/seed.php   Nạp dữ liệu mẫu chưa nạp, theo thứ tự phụ thuộc. Chỉ chạy khi APP_ENV=dev. */
declare(strict_types=1);
require __DIR__ . '/_common.php';

try {
    $env = load_env();
    if (($env['APP_ENV'] ?? '') !== 'dev') {
        throw new RuntimeException('Chỉ nạp dữ liệu mẫu khi APP_ENV=dev.');
    }
    $main = connect_db($env, 'main');
    $main->exec('CREATE TABLE IF NOT EXISTS sys001_seed (
        file_name  VARCHAR(190) NOT NULL PRIMARY KEY,
        applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB');
    $done = $main->query('SELECT file_name FROM sys001_seed')->fetchAll(PDO::FETCH_COLUMN);
    $record = $main->prepare('INSERT INTO sys001_seed (file_name) VALUES (?)');
    $groups = module_groups();
    $count = 0;

    foreach (modules_by_dependency($groups) as $code => $dir) {
        $pdo = null;
        foreach (glob("$dir/Seeds/*.sql") as $file) {
            $name = basename($file);
            if (!preg_match(SEED_PATTERN, $name, $m) || $m[1] !== $code) {
                throw new RuntimeException('Tên file dữ liệu mẫu không hợp lệ: ' . relative_path($file));
            }
            if (in_array($name, $done, true)) {
                continue;
            }
            $pdo ??= connect_db($env, $groups[substr($code, 0, 3)]['db']);
            $pdo->beginTransaction(); // seed chỉ có lệnh ghi dữ liệu nên rollback được
            try {
                run_sql_file($pdo, $file, $env);
                $pdo->commit();
            } catch (PDOException $e) {
                $pdo->rollBack();
                throw new RuntimeException("$name: {$e->getMessage()}");
            }
            $record->execute([$name]);
            echo "Đã nạp: $name\n";
            $count++;
        }
    }
    echo "Xong: nạp mới $count file\n";
} catch (Throwable $e) {
    fwrite(STDERR, 'LỖI: ' . $e->getMessage() . "\n");
    exit(1);
}

/** Module được phụ thuộc đứng trước. Phụ thuộc vòng do check-naming.php phát hiện. */
function modules_by_dependency(array $groups): array
{
    $dirs = module_dirs();
    uksort($dirs, fn ($a, $b) => [(int) $groups[substr($a, 0, 3)]['sort_order'], $a] <=> [(int) $groups[substr($b, 0, 3)]['sort_order'], $b]);
    $ordered = [];
    $visited = [];
    $visit = function (string $code) use (&$visit, &$ordered, &$visited, $dirs): void {
        if (isset($visited[$code]) || !isset($dirs[$code])) {
            return;
        }
        $visited[$code] = true;
        $manifest = json_decode(file_get_contents("{$dirs[$code]}/module.json"), true, 32, JSON_THROW_ON_ERROR);
        foreach ($manifest['requires'] ?? [] as $target) {
            $visit($target);
        }
        $ordered[$code] = $dirs[$code];
    };
    foreach (array_keys($dirs) as $code) {
        $visit($code);
    }
    return $ordered;
}
