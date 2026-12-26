<?php
/** php bin/reset.php --yes   XÓA MỌI BẢNG trong hai database của app6 để cài lại từ đầu. Chỉ chạy khi APP_ENV=dev. */
declare(strict_types=1);
require __DIR__ . '/_common.php';

try {
    $env = load_env();
    if (($env['APP_ENV'] ?? '') !== 'dev') {
        throw new RuntimeException('Chỉ được xóa khi APP_ENV=dev.');
    }
    $confirmed = ($argv[1] ?? '') === '--yes';
    foreach (database_names($env) as $key => $name) {
        $pdo = connect_db($env, $key);
        $tables = $pdo->query('SHOW FULL TABLES')->fetchAll(PDO::FETCH_KEY_PAIR);
        echo "$name: " . count($tables) . " bảng và view\n";
        if (!$confirmed) {
            continue;
        }
        $pdo->exec('SET FOREIGN_KEY_CHECKS = 0');
        foreach ($tables as $table => $type) {
            $pdo->exec('DROP ' . ($type === 'VIEW' ? 'VIEW' : 'TABLE') . " `$table`");
        }
    }
    echo $confirmed
        ? "Đã xóa. Chạy tiếp: php bin/migrate.php, rồi php bin/seed.php\n"
        : "Chưa xóa gì. Để xóa toàn bộ, chạy: php bin/reset.php --yes\n";
} catch (Throwable $e) {
    fwrite(STDERR, 'LỖI: ' . $e->getMessage() . "\n");
    exit(1);
}
