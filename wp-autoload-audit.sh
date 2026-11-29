#!/usr/bin/env bash
set -euo pipefail

# wp-autoload-audit.sh | PTPAC webmedia (https://ptpac.pt)
# Diagnóstico read-only da tabela wp_options via WP-CLI.

WP_FLAGS=(--skip-plugins --skip-themes)

if ! command -v wp >/dev/null 2>&1; then
    echo "Erro: WP-CLI não encontrado no PATH." >&2
    exit 1
fi

if ! wp "${WP_FLAGS[@]}" core is-installed >/dev/null 2>&1; then
    echo "Erro: executa este script dentro da raiz de uma instalação WordPress." >&2
    exit 1
fi

PREFIX="$(wp "${WP_FLAGS[@]}" db prefix | tr -d '\r\n')"
OPTIONS_TABLE="${PREFIX}options"

echo "=== Diagnóstico de Autoload (${OPTIONS_TABLE}) ==="
echo

echo "1) Resumo de Autoload:"
wp "${WP_FLAGS[@]}" db query "
SELECT
    COUNT(*) AS autoload_rows,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024, 2) AS total_kb,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024 / 1024, 2) AS total_mb
FROM \`${OPTIONS_TABLE}\`
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on');
"

echo "2) Distribuição por estado de autoload:"
wp "${WP_FLAGS[@]}" db query "
SELECT
    autoload,
    COUNT(*) AS total_rows,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024, 2) AS total_kb
FROM \`${OPTIONS_TABLE}\`
GROUP BY autoload
ORDER BY total_kb DESC;
"

echo "3) Top 20 maiores opções em autoload:"
wp "${WP_FLAGS[@]}" db query "
SELECT
    option_name,
    autoload,
    ROUND(OCTET_LENGTH(option_value) / 1024, 2) AS size_kb
FROM \`${OPTIONS_TABLE}\`
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on')
ORDER BY OCTET_LENGTH(option_value) DESC
LIMIT 20;
"

echo "4) Transientes expirados:"
wp "${WP_FLAGS[@]}" db query "
SELECT
    COUNT(a.option_id) AS expired_transients,
    ROUND(COALESCE(SUM(OCTET_LENGTH(a.option_value) + COALESCE(OCTET_LENGTH(b.option_value), 0)), 0) / 1024, 2) AS total_kb
FROM \`${OPTIONS_TABLE}\` a
LEFT JOIN \`${OPTIONS_TABLE}\` b
    ON b.option_name = CONCAT('_transient_', SUBSTRING(a.option_name, 20))
WHERE a.option_name LIKE '\_transient\_timeout\_%'
  AND a.option_value REGEXP '^[0-9]+\$'
  AND CAST(a.option_value AS UNSIGNED) < UNIX_TIMESTAMP();
"
