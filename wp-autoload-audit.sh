#!/usr/bin/env bash
set -euo pipefail

# wp-autoload-audit.sh | PTPAC webmedia (https://ptpac.pt)
# Diagnóstico read-only da tabela wp_options via WP-CLI.

if ! command -v wp >/dev/null 2>&1; then
    echo "Erro: WP-CLI não encontrado no PATH." >&2
    exit 1
fi

if ! wp core is-installed >/dev/null 2>&1; then
    echo "Erro: executa este script dentro da raiz de uma instalação WordPress." >&2
    exit 1
fi

PREFIX="$(wp db prefix | tr -d '\r\n')"
OPTIONS_TABLE="${PREFIX}options"

echo "=== Diagnóstico de Autoload (${OPTIONS_TABLE}) ==="
echo

echo "1) Resumo de Autoload:"
wp db query "
SELECT
    COUNT(*) AS autoload_rows,
    ROUND(SUM(OCTET_LENGTH(option_value)) / 1024, 2) AS total_kb,
    ROUND(SUM(OCTET_LENGTH(option_value)) / 1024 / 1024, 2) AS total_mb
FROM \`${OPTIONS_TABLE}\`
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on');
"

echo "2) Top 20 Maiores Opções em Autoload:"
wp db query "
SELECT
    option_name,
    autoload,
    ROUND(OCTET_LENGTH(option_value) / 1024, 2) AS size_kb
FROM \`${OPTIONS_TABLE}\`
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on')
ORDER BY OCTET_LENGTH(option_value) DESC
LIMIT 20;
"

echo "3) Transientes Expirados:"
wp db query "
SELECT
    COUNT(a.option_id) AS expired_transients,
    ROUND(SUM(OCTET_LENGTH(a.option_value) + OCTET_LENGTH(b.option_value)) / 1024, 2) AS total_kb
FROM \`${OPTIONS_TABLE}\` a
INNER JOIN \`${OPTIONS_TABLE}\` b
    ON b.option_name = REPLACE(a.option_name, '_transient_timeout_', '_transient_')
WHERE a.option_name LIKE '\_transient\_timeout\_%'
  AND CAST(a.option_value AS UNSIGNED) < UNIX_TIMESTAMP();
"
