-- wp-autoload-audit | PTPAC webmedia (https://ptpac.pt)
-- Queries de diagnóstico (apenas leitura). Ajusta o prefixo `wp_` se a tua instalação usar outro.

-- 1. Peso total das opções carregadas automaticamente (compatível com WP < 6.6 e WP >= 6.6)
SELECT
    COUNT(*) AS autoload_rows,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024, 2) AS total_kb,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024 / 1024, 2) AS total_mb
FROM wp_options
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on');

-- 2. Distribuição por estado de autoload
SELECT
    autoload,
    COUNT(*) AS total_rows,
    ROUND(COALESCE(SUM(OCTET_LENGTH(option_value)), 0) / 1024, 2) AS total_kb
FROM wp_options
GROUP BY autoload
ORDER BY total_kb DESC;

-- 3. Top 20 maiores opções em autoload
SELECT
    option_name,
    autoload,
    ROUND(OCTET_LENGTH(option_value) / 1024, 2) AS size_kb
FROM wp_options
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on')
ORDER BY OCTET_LENGTH(option_value) DESC
LIMIT 20;

-- 4. Contagem e peso real de transientes expirados (inclui timeouts órfãos)
SELECT
    COUNT(a.option_id) AS expired_transients,
    ROUND(COALESCE(SUM(OCTET_LENGTH(a.option_value) + COALESCE(OCTET_LENGTH(b.option_value), 0)), 0) / 1024, 2) AS total_kb
FROM wp_options a
LEFT JOIN wp_options b
    ON b.option_name = CONCAT('_transient_', SUBSTRING(a.option_name, 20))
WHERE a.option_name LIKE '\_transient\_timeout\_%'
  AND a.option_value REGEXP '^[0-9]+$'
  AND CAST(a.option_value AS UNSIGNED) < UNIX_TIMESTAMP();
