# agents-plugins

Marketplace wtyczek dla [Claude Code](https://claude.com/claude-code).

Dostępne wtyczki: `babysit-pr`, `docstyle`, `eli`, `refine` i `visual-prompt`. Wtyczki są od siebie niezależne, więc instaluj tylko te, których potrzebujesz.

Wtyczka `docstyle` ma dwa skille: `docstyle` stosuje przewodnik stylu Google do dokumentacji technicznej, a `unslop` usuwa z tekstu wzorce pisania AI. Jeśli masz zainstalowaną dawną wtyczkę `unslop`, odinstaluj ją i używaj `/docstyle:unslop`.

## Instalacja

1. Dodaj marketplace:

   ```bash
   claude plugin marketplace add ethantiv/agents-plugins
   ```

2. Zainstaluj wtyczkę, na przykład `docstyle`:

   ```bash
   claude plugin install docstyle@ethantiv-plugins
   ```

3. Sprawdź instalację:

   ```bash
   claude plugin marketplace list
   ```

W sesji Claude Code możesz zamiast tego użyć poleceń `/plugin marketplace add` i `/plugin install`.

## Wymagania

Wtyczki, których nie ma w tabeli, potrzebują tylko Claude Code.

| Wtyczka | Wymagania |
| --- | --- |
| `babysit-pr` | `git`, `jq` i `gh` zalogowane do GitHuba |

Żeby zmienić sposób scalania w `babysit-pr`, ustaw `BABYSIT_MERGE_METHOD` na `merge` (domyślnie), `squash` albo `rebase`. Jeśli workflow recenzji nazywa się inaczej niż `claude-code-review.yml`, ustaw `BABYSIT_REVIEW_WORKFLOW`.

## Licencja

[MIT](LICENSE)
