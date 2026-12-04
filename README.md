# agents-plugins

Marketplace wtyczek dla [Claude Code](https://claude.com/claude-code). Wtyczki `docstyle`, `eli`, `refine` i `visual-prompt` działają też w Codex i GitHub Copilot CLI.

Dostępne wtyczki: `babysit-pr`, `docstyle`, `eli`, `refine` i `visual-prompt`. Wtyczki są od siebie niezależne, więc instaluj tylko te, których potrzebujesz.

Wtyczka `docstyle` ma dwa skille: `docstyle` stosuje przewodnik stylu Google do dokumentacji technicznej, a `unslop` usuwa z tekstu wzorce pisania AI. Jeśli masz zainstalowaną dawną wtyczkę `unslop`, odinstaluj ją i używaj `/docstyle:unslop`.

## Instalacja w Claude Code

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

## Instalacja w Codex

```sh
codex plugin marketplace add ethantiv/agents-plugins
codex plugin add docstyle@ethantiv-plugins
```

Uruchom sesję ponownie i wywołaj skill jako `$<wtyczka>:<skill>`, na przykład `$docstyle:unslop`.

## Instalacja w GitHub Copilot CLI

```sh
copilot plugin marketplace add ethantiv/agents-plugins
copilot plugin install docstyle@ethantiv-plugins
```

Rozpocznij nową sesję i wywołaj skill jako `/<skill>`, na przykład `/unslop`. Jeśli dwie wtyczki mają skill o tej samej nazwie, wybierz go z listy skilli.

## Wymagania

Wtyczki, których nie ma w tabeli, potrzebują tylko CLI hosta.

| Wtyczka | Wymagania |
| --- | --- |
| `babysit-pr` | `git`, `jq` i `gh` zalogowane do GitHuba |

Żeby zmienić sposób scalania w `babysit-pr`, ustaw `BABYSIT_MERGE_METHOD` na `merge` (domyślnie), `squash` albo `rebase`. Jeśli workflow recenzji nazywa się inaczej niż `claude-code-review.yml`, ustaw `BABYSIT_REVIEW_WORKFLOW`.

## Licencja

[MIT](LICENSE)
