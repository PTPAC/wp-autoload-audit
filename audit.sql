-- wp-autoload-audit | PTPAC webmedia (https://ptpac.pt)
-- Queries de diagnóstico (apenas leitura). Ajusta o prefixo `wp_` se a tua instalação usar outro.

-- 1. Peso total das opções carregadas automaticamente (compatível com WP < 6.6 e WP >= 6.6)
SELECT
    COUNT(*) AS autoload_rows,
    ROUND(SUM(OCTET_LENGTH(option_value)) / 1024, 2) AS total_kb,
    ROUND(SUM(OCTET_LENGTH(option_value)) / 1024 / 1024, 2) AS total_mb
FROM wp_options
WHERE autoload IN ('yes', 'on', 'auto', 'auto-on');

-- 2. Distribuição por estado de autoload
SELECT
    autoload,
    COUNT(*) AS total_rows,
    ROUND(SUM(OCTET_LENGTH(option_value)) / 1024, 2) AS total_kb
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

-- 4. Contagem e peso real de transientes expirados
SELECT
    COUNT(a.option_id) AS expired_transients,
    ROUND(SUM(OCTET_LENGTH(a.option_value) + OCTET_LENGTH(b.option_value)) / 1024, 2) AS total_kb
FROM wp_options a
INNER JOIN wp_options b
    ON b.option_name = REPLACE(a.option_name, '_transient_timeout_', '_transient_')
WHERE a.option_name LIKE '\_transient\_timeout\_%'
  AND CAST(a.option_value AS UNSIGNED) < UNIX_TIMESTAMP();
