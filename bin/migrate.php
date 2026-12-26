<?php
/**
 * php bin/migrate.php --status   Liệt kê migration chưa chạy
 * php bin/migrate.php            Chạy migration, rồi đồng bộ danh bạ module từ config/*.csv
 */
declare(strict_types=1);
require __DIR__ . '/_common.php';

$option = $argv[1] ?? '';
if (!in_array($option, ['', '--status'], true)) {
    exit("Tùy chọn không hợp lệ: $option\n");
}

try {
    run($option === '--status');
} catch (Throwable $e) {
    fwrite(STDERR, 'LỖI: ' . $e->getMessage() . "\n");
    exit(1);
}

function run(bool $statusOnly): void
{
    $env = load_env();
    $main = connect_db($env, 'main');
    $hasTable = (bool) $main->query("SHOW TABLES LIKE 'sys001\\_migration'")->fetchColumn();
    $done = $hasTable
        ? $main->query('SELECT file_name, checksum FROM sys001_migration')->fetchAll(PDO::FETCH_KEY_PAIR)
        : [];

    $groups = module_groups();
    $pending = [];
    foreach (find_migrations($groups) as $file) {
        $name = basename($file);
        if (!isset($done[$name])) {
            $pending[] = $file;
        } elseif ($done[$name] !== checksum($file)) {
            throw new RuntimeException("$name đã chạy nhưng nội dung bị sửa. Hãy khôi phục file và tạo migration mới.");
        }
    }

    echo 'Đã chạy: ' . count($done) . ', chưa chạy: ' . count($pending) . "\n";
    foreach ($pending as $file) {
        echo ' - ' . basename($file) . "\n";
    }
    if ($statusOnly) {
        return;
    }

    $main->exec('CREATE TABLE IF NOT EXISTS sys001_migration (
        file_name  VARCHAR(190) NOT NULL PRIMARY KEY,
        checksum   CHAR(64) NOT NULL,
        applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB');
    $record = $main->prepare('INSERT INTO sys001_migration (file_name, checksum) VALUES (?, ?)');

    foreach ($pending as $file) {
        $name = basename($file);
        try {
            run_sql_file(connect_db($env, $groups[substr($name, 0, 3)]['db']), $file, $env);
        } catch (PDOException $e) {
            throw new RuntimeException("$name: {$e->getMessage()}\nCác câu lệnh trước đó trong file có thể đã có hiệu lực. Hãy kiểm tra trước khi chạy lại.");
        }
        $record->execute([$name, checksum($file)]);
        echo "Xong: $name\n";
    }
    sync_registry($main, $groups);
}

/** Sắp theo ngày, số thứ tự, thứ tự nhóm, mã module. */
function find_migrations(array $groups): array
{
    $sorted = [];
    foreach (module_dirs() as $dir) {
        foreach (glob("$dir/migrations/*.sql") as $file) {
            if (!preg_match(MIGRATION_PATTERN, basename($file), $m) || !isset($groups[substr($m[1], 0, 3)])) {
                throw new RuntimeException('Tên migration không hợp lệ: ' . relative_path($file));
            }
            $sorted[sprintf('%s_%s_%05d_%s', $m[2], $m[3], $groups[substr($m[1], 0, 3)]['sort_order'], basename($file))] = $file;
        }
    }
    ksort($sorted, SORT_STRING);
    return array_values($sorted);
}

/** Bỏ khác biệt xuống dòng để Windows và Linux cho cùng kết quả. */
function checksum(string $file): string
{
    return hash('sha256', str_replace("\r\n", "\n", file_get_contents($file)));
}

function sync_registry(PDO $pdo, array $groups): void
{
    $dirs = module_dirs();
    $pdo->beginTransaction();
    $save = $pdo->prepare('INSERT INTO sys001_module_group (code, name, layer, sort_order) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE name = VALUES(name), layer = VALUES(layer), sort_order = VALUES(sort_order)');
    foreach ($groups as $code => $g) {
        $save->execute([$code, $g['name'], $g['layer'], $g['sort_order']]);
    }
    $save = $pdo->prepare('INSERT INTO sys001_module (code, group_code, name, version, status) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE name = VALUES(name), version = VALUES(version), status = VALUES(status)');
    $registry = module_registry();
    $manifests = [];
    foreach ($registry as $code => $m) {
        $manifest = isset($dirs[$code]) && is_file("{$dirs[$code]}/module.json")
            ? json_decode(file_get_contents("{$dirs[$code]}/module.json"), true, 32, JSON_THROW_ON_ERROR)
            : [];
        $save->execute([$code, substr($code, 0, 3), $m['name'], $manifest['version'] ?? null, $m['status']]);
        $manifests[$code] = $manifest;
    }

    // Quyền không còn khai báo thì tắt, không xóa, để giữ lịch sử gán vai trò.
    $pdo->exec('UPDATE sys001_permission SET is_active = 0');
    $save = $pdo->prepare('INSERT INTO sys001_permission (code, module_code, entity, action) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE is_active = 1');
    $permissions = 0;
    foreach ($manifests as $code => $manifest) {
        foreach ($manifest['permissions'] ?? [] as $entity => $actions) {
            foreach ($actions as $action) {
                $save->execute(["$code.$entity.$action", $code, $entity, $action]);
                $permissions++;
            }
        }
    }
    $pdo->commit();
    echo 'Đã đồng bộ danh bạ: ' . count($groups) . ' nhóm, ' . count($registry) . " module, $permissions quyền\n";
}
