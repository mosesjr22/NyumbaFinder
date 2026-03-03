<?php
define('DB_HOST', 'localhost');
define('DB_NAME', 'nyumbafinder');
define('DB_USER', 'root');
define('DB_PASS', '');
define('DB_PORT', '3306');
define('UPLOAD_DIR', __DIR__ . '/uploads/rooms/');
define('UPLOAD_URL', '/nyumbafinder/uploads/rooms/');
define('MAX_IMG_SIZE', 5 * 1024 * 1024);
define('TOKEN_EXPIRY', 60 * 60 * 24 * 30);

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Content-Type: application/json; charset=UTF-8');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit; }

function db(): PDO {
    static $pdo = null;
    if ($pdo) return $pdo;
    try {
        $pdo = new PDO("mysql:host=".DB_HOST.";dbname=".DB_NAME.";port=".DB_PORT.";charset=utf8mb4",
            DB_USER, DB_PASS,
            [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC, PDO::ATTR_EMULATE_PREPARES=>false]);
    } catch (PDOException $e) { jsonError('DB error: '.$e->getMessage(), 500); }
    return $pdo;
}
function jsonOk($data=null, string $msg='Success'): void { echo json_encode(['success'=>true,'message'=>$msg,'data'=>$data]); exit; }
function jsonError(string $msg='Error', int $code=400): void { http_response_code($code); echo json_encode(['success'=>false,'message'=>$msg,'data'=>null]); exit; }
function getAuthUser(): ?array {
    $h=getallheaders(); $auth=$h['Authorization']??$h['authorization']??'';
    if(!$auth||!str_starts_with($auth,'Bearer ')) return null;
    $token=trim(substr($auth,7));
    $s=db()->prepare("SELECT u.*,s.token FROM users u JOIN user_sessions s ON s.user_id=u.id WHERE s.token=? AND s.expires_at>NOW() AND u.is_active=1");
    $s->execute([$token]); return $s->fetch()?:null;
}
function requireAuth(): array { $u=getAuthUser(); if(!$u) jsonError('Unauthorized',401); return $u; }
function requireRole(string ...$roles): array { $u=requireAuth(); if(!in_array($u['role'],$roles)) jsonError('Access denied',403); return $u; }
function body(): array { return json_decode(file_get_contents('php://input'),true)??[]; }
function clean(string $v): string { return trim(htmlspecialchars($v,ENT_QUOTES,'UTF-8')); }
function cleanInt($v): ?int { return is_numeric($v)?(int)$v:null; }
function cleanFloat($v): ?float { return is_numeric($v)?(float)$v:null; }
function roomLabel(string $t): string { return ['single_room'=>'Single Room','bedsitter'=>'Bedsitter','self_contained'=>'Self-Contained','1_bedroom'=>'1 Bedroom','2_bedroom'=>'2 Bedrooms','3_bedroom'=>'3 Bedrooms','studio'=>'Studio Apt'][$t]??$t; }
function waterLabel(string $w): string { return ['included'=>'Included','pay_per_unit'=>'Pay Per Unit','borehole'=>'Borehole','tank'=>'Water Tank','none'=>'Not Available'][$w]??$w; }
function elecLabel(string $e): string { return ['token'=>'Token/Prepaid','included'=>'Included','shared'=>'Shared Meter'][$e]??$e; }
