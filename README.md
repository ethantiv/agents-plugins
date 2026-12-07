# agents-plugins

Marketplace wtyczek dla [Claude Code](https://claude.com/claude-code).

Dostępne wtyczki: `babysit-pr`, `docstyle`, `eli`, `refine` i `visual-prompt`. Wtyczki są od siebie niezależne, więc instaluj tylko te, których potrzebujesz.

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

`visual-prompt` działa też w Antigravity. Zainstaluj ją poleceniem `agy plugin install https://github.com/ethantiv/agents-plugins/tree/main/plugins/visual-prompt`, które konwertuje wtyczkę z formatu Claude Code.

Żeby zmienić sposób scalania w `babysit-pr`, ustaw `BABYSIT_MERGE_METHOD` na `merge` (domyślnie), `squash` albo `rebase`. Jeśli workflow recenzji nazywa się inaczej niż `claude-code-review.yml`, ustaw `BABYSIT_REVIEW_WORKFLOW`.

## Licencja

[MIT](LICENSE)
