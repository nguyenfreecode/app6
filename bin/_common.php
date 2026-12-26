<?php
declare(strict_types=1);

const ROOT = __DIR__ . '/..';
const SEED_PATTERN = '/^([a-z]{3}\d{3})_(\d{2})_[a-z0-9_]+\.sql$/';
const MIGRATION_PATTERN = '/^([a-z]{3}\d{3})_(\d{8})_(\d{2})_[a-z0-9_]+\.sql$/';

/** Đọc CSV có dòng tiêu đề, trả về mảng theo cột "code". */
function read_csv(string $path): array
{
    $handle = fopen($path, 'r') ?: throw new RuntimeException("Không mở được $path");
    $header = fgetcsv($handle, null, ',', '"', '');
    $header[0] = preg_replace('/^\xEF\xBB\xBF/', '', $header[0]); // Excel hay thêm BOM
    $rows = [];
    while (($line = fgetcsv($handle, null, ',', '"', '')) !== false) {
        if ($line === [null]) {
            continue;
        }
        if (count($line) !== count($header)) {
            throw new RuntimeException("$path: sai số cột ở dòng: " . implode(',', $line));
        }
        $row = array_combine($header, $line);
        if (isset($rows[$row['code']])) {
            throw new RuntimeException("$path: trùng mã {$row['code']}");
        }
        $rows[$row['code']] = $row;
    }
    fclose($handle);
    return $rows;
}

function module_groups(): array
{
    return read_csv(ROOT . '/config/module-groups.csv');
}

function module_registry(): array
{
    return read_csv(ROOT . '/config/module-registry.csv');
}

function load_env(): array
{
    $env = is_file(ROOT . '/.env') ? parse_ini_file(ROOT . '/.env', false, INI_SCANNER_RAW) : false;
    if ($env === false) {
        throw new RuntimeException('Thiếu file .env hoặc sai cú pháp. Hãy chép từ .env.example.');
    }
    return $env;
}

/** Kết nối bằng tài khoản migrate. $key: main hoặc web. */
function connect_db(array $env, string $key): PDO
{
    $name = database_names($env)[$key];
    return new PDO(
        "mysql:host={$env['DB_HOST']};port={$env['DB_PORT']};dbname=$name;charset=utf8mb4",
        $env['DB_MIGRATE_USER'],
        $env['DB_MIGRATE_PASS'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
}

function database_names(array $env): array
{
    return ['main' => $env['DB_MAIN'], 'web' => $env['DB_WEB']];
}

/** Chạy mọi câu lệnh trong file SQL, thay {{db.main}} và {{db.web}}. */
function run_sql_file(PDO $pdo, string $file, array $env): void
{
    $names = database_names($env);
    $sql = strtr(file_get_contents($file), ['{{db.main}}' => $names['main'], '{{db.web}}' => $names['web']]);
    $statement = $pdo->query($sql);
    while ($statement->nextRowset()); // duyệt hết để lỗi ở câu lệnh sau không bị bỏ qua
}

/** Thư mục các module có trên đĩa: mã module => đường dẫn. */
function module_dirs(): array
{
    $dirs = [];
    foreach (glob(ROOT . '/app/Modules/*/*', GLOB_ONLYDIR) as $dir) {
        $dirs[strtolower(basename($dir))] = $dir;
    }
    return $dirs;
}

function relative_path(string $path): string
{
    return str_replace('\\', '/', substr($path, strlen(ROOT) + 1));
}
