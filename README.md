# wp-autoload-audit

Utilitário leve (**SQL + WP-CLI**) para diagnosticar peso excessivo na tabela `wp_options` (dados em `autoload`) e transientes expirados em instalações WordPress e WooCommerce.

## Porquê auditar o `autoload`?

Em cada pedido HTTP ao WordPress, todas as opções marcadas para carregamento automático são lidas para memória pelo PHP. Com o tempo, plugins removidos, logs mal configurados ou transientes acumulados podem fazer este bloco ultrapassar facilmente **1 MB**, degradando o TTFB e o consumo de RAM mesmo com caching ativo.

Compatível com os valores de `autoload` clássicos (`yes`) e com os novos estados introduzidos no WordPress 6.6+ (`on`, `auto`, `auto-on`).

## Referências de diagnóstico

| Peso total em `autoload` | Estado |
|---|---|
| `< 500 KB` | Saudável |
| `500 KB – 1 MB` | Atenção (rever opções maiores) |
| `> 1 MB` | Crítico — impacto direto em performance |

## Utilização

### Via WP-CLI (recomendado)
Deteta automaticamente o prefixo da base de dados e executa apenas consultas de leitura (*read-only*):

```bash
chmod +x wp-autoload-audit.sh
./wp-autoload-audit.sh
