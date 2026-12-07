# agents-plugins

Zestaw niezależnych wtyczek i skilli dla agentów AI: [Claude Code](https://claude.com/claude-code), Antigravity CLI (`agy`) oraz narzędzi zgodnych ze standardem Agent Skills (na przykład Codex CLI). Instaluj tylko te wtyczki, których potrzebujesz.

## Kompatybilność

| Wtyczka | Claude Code | Antigravity (`agy`) | Codex / Agent Skills | Dodatkowe wymagania |
| --- | --- | --- | --- | --- |
| `babysit-pr` | Tak (w tym `--loop` i `--push`) | Tak (pętla przez `schedule`) | Tak (pojedynczy przebieg) | `git`, `jq` i `gh` zalogowane do GitHuba |
| `docstyle` | Tak | Tak | Tak | Brak |
| `eli` | Tak | Tak | Tak | Brak |
| `refine` | Tak | Tak | Tak | Brak |
| `visual-prompt` | Tak | Tak | Tak | Brak |

## Instalacja

### Claude Code

1. Dodaj marketplace:

   ```bash
   claude plugin marketplace add ethantiv/agents-plugins
   ```

2. Zainstaluj wybraną wtyczkę, na przykład `docstyle`:

   ```bash
   claude plugin install docstyle@ethantiv-plugins
   ```

3. Sprawdź instalację:

   ```bash
   claude plugin marketplace list
   ```

W sesji Claude Code możesz zamiast tego użyć poleceń `/plugin marketplace add` i `/plugin install`.

### Antigravity CLI (`agy`)

Zainstaluj wybraną wtyczkę bezpośrednio z repozytorium (`agy` konwertuje format Claude Code przy instalacji):

```bash
agy plugin install https://github.com/ethantiv/agents-plugins/tree/main/plugins/docstyle
```

### Codex CLI i inne agenty (Agent Skills)

Każdy skill leży w `plugins/<wtyczka>/skills/<skill>/` i jest samowystarczalny (zawiera własne `references/`, `examples/` i `scripts/`). Skopiuj wybrany katalog skilla do katalogu skilli swojego agenta (na przykład `~/.codex/skills/<skill>`) albo zadeklaruj go w `ai-devcontainer-sync`.

## Konfiguracja `babysit-pr`

Żeby zmienić sposób scalania w `babysit-pr`, ustaw `BABYSIT_MERGE_METHOD` na `merge` (domyślnie), `squash` albo `rebase`. Jeśli workflow recenzji nazywa się inaczej niż `claude-code-review.yml`, ustaw `BABYSIT_REVIEW_WORKFLOW`.

## Walidacja

Żeby sprawdzić przenośność skilli, spójność manifestów i testy `babysit-pr`, uruchom:

```bash
bash scripts/validate.sh
```

## Licencja

[MIT](LICENSE)
