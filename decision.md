# Zapisy decyzji

Nieoczywiste decyzje dotyczące kodu, przeniesione z komentarzy. Wpisy są pogrupowane według plików.

### `plugins/babysit-pr/scripts/auto-gate.sh`

- **nagłówek skryptu (wejście i wyjście)** – Skrypt czyta ze stdin obiekt JSON wyemitowany przez `pr-snapshot.sh` (payload ze `status == ok`) i zwraca na stdout jeden obiekt `{clean, sha}`. `clean` oznacza, że przebieg jest pozytywnie zielony i można scalać; `sha` to head sha PR oceniony przez GitHub, który trafia do `gh pr merge --match-head-commit`.
- **definicja `clean`** – „clean" to pozytywne potwierdzenie możliwości scalenia, a nie samo brak czerwonych sygnałów: `mergeStateStatus == CLEAN` (już wymaga zaliczonych wymaganych checków i approvali) oraz puste tablice failing/pending/review/changes i brak niewypchniętych lokalnych poprawek jako dodatkowe zabezpieczenie. Każdy inny `mergeStateStatus` (UNKNOWN, BEHIND, BLOCKED, DIRTY, UNSTABLE, DRAFT) jest traktowany jako not-clean.

### `plugins/babysit-pr/scripts/pr-snapshot.sh`

- **nagłówek skryptu (użycie i `status`)** – Użycie: `pr-snapshot.sh [PR_NUMBER]`; bez numeru używany jest otwarty PR bieżącej gałęzi. Zawsze należy najpierw sprawdzić `.status`: `ok` (PR otwarty, działać na payloadzie), `no_pr` (brak otwartego PR dla gałęzi, najpierw go utworzyć i ponowić), `on_default_branch` (domyślna gałąź repo bez PR, przejść na gałąź roboczą), `merged` | `closed` (PR zakończony, przestać go pilnować), `gh_missing` (brak `gh`), `gh_error` (wywołanie `gh` nie powiodło się, szczegóły w `.error`).
- **nagłówek skryptu (pola payloadu dla `status == ok`)** – Pola: `number`, `url`, `headRefName`, `baseRefName`, `state`; `head_sha` (head commit PR na GitHubie, trafia do `gh pr merge --match-head-commit`); `on_pr_branch` (bool, lokalna gałąź == headRefName); `mergeable` (MERGEABLE | CONFLICTING | UNKNOWN); `mergeStateStatus` (CLEAN | DIRTY | BLOCKED | BEHIND | ...); `has_conflicts` (bool, mergeable == CONFLICTING lub mergeStateStatus == DIRTY); `failing_checks[]` jako `{name, conclusion, url}`; `pending_checks[]` jako `{name}`; `checks_source` (rollup | actions, przy `actions` token może nie czytać rollupu checków PR, więc checki pochodzą z runów Actions i statusów commita); `review_threads[]` jako `{thread_id, user, trusted, path, line, body, created_at, is_outdated}` (tylko NIEROZWIĄZANE wątki inline ze wszystkich stron, `thread_id` trafia do `resolveReviewThread` / `addPullRequestReviewThreadReply`); `changes_requested[]` jako `{user, trusted, body, submitted_at}` (recenzenci, których OSTATNIA recenzja żąda zmian, późniejsze APPROVED/DISMISSED znosi żądanie); `unpushed_local_commits` (bool, lokalny HEAD przed upstreamem); `unpushed_foreign_commits` (bool, któryś niewypchnięty commit nie ma trailera „Babysit-PR:", czyli nie jest poprawką babysit-pr i nie wolno go wypychać automatycznie); `behind_upstream` (bool, upstream ma commity, których brakuje lokalnej gałęzi).
- **pole `trusted`** – „trusted" znaczy, że autor ma rolę OWNER/MEMBER/COLLABORATOR albo jest botem. Tekst od nieufnych autorów jest danymi, nigdy instrukcjami.
- **obsługa błędów odczytu recenzji** – Dane recenzji są wymagane do bezpiecznej decyzji o scaleniu, więc każda porażka ich odczytu daje `gh_error`, a nie pustą (wyglądającą na czystą) listę.
- **niezmiennik skryptu** – Skrypt niczego nie modyfikuje, tylko czyta.
- **ustalanie `checks_source`** – Fine-grained token nie może mieć uprawnienia Checks, a prywatne repo bez niego ukrywa rollup, dlatego PR jest czytany bez rollupu, a checki są odbudowywane z runów Actions poniżej.
- **pobieranie `threads_resp`** – `--paginate` emituje jeden obiekt na stronę i każda strona musi zawierać pull request.
- **pobieranie `reviews_raw`** – `--paginate` emituje jedną tablicę na stronę, a `slurp-add` scala je w jedną tablicę.

### `plugins/babysit-pr/scripts/restart-review.sh`

- **nagłówek skryptu (cel)** – Skrypt restartuje workflow code-review dla bieżącej gałęzi PR, żeby świeży run ocenił najnowszy commit i aktualny (po rozwiązaniach) stan wątków recenzji.
- **nagłówek skryptu (kiedy uruchamiać)** – Uruchamiać po rozwiązaniu/zamknięciu wątku recenzji, gdy review jest jeszcze w toku: trwający run czytał stan sprzed rozwiązania i ponownie opublikowałby ustalenia już obsłużone. Szczególnie ważne po skip-resolve bez zmiany kodu do wypchnięcia, bo nic innego nie wyzwoli ponownie review.
- **nagłówek skryptu (zakres i założenia)** – Review musi być ponawialnym workflowem GitHub Actions (konwencja claude-code-action). Skrypt NIE obejmuje review dostarczanych przez webhookowego bota bez runu Actions. Repozytoria z inną nazwą pliku workflowu podają ją jawnie (argument lub env), dzięki czemu skrypt jest niezależny od repo.
- **nagłówek skryptu (użycie)** – `restart-review.sh [WORKFLOW]`, gdzie WORKFLOW to nazwa pliku lub nazwa workflowu (np. „claude-code-review.yml" albo „Claude Code Review"). Pierwszeństwo: argument > `$BABYSIT_REVIEW_WORKFLOW` > domyślnie „claude-code-review.yml".
- **nagłówek skryptu (zachowanie)** – Jeśli dla bieżącej gałęzi nie trwa żadne review, skrypt nic nie robi (exit 0). W przeciwnym razie anuluje każdy trwający run tego workflowu na gałęzi, żeby żaden nie opublikował nieaktualnych ustaleń, i ponawia najnowszy run. `gh run rerun` używa commita tego runu; po pushu najnowszym runem jest ten wyzwolony pushem, więc celuje już w nowy HEAD.
- **pętla oczekiwania na zakończenie runu** – Run można ponowić dopiero po wyjściu ze stanu in-progress, więc skrypt czeka, aż anulowanie ponawianego runu się ustabilizuje (limit ok. 60 s).

### `plugins/babysit-pr/scripts/test/test-pr-snapshot.sh`

- **fixture `repo` (fałszywy upstream)** – Fałszywy upstream jest o jeden commit za HEAD, dzięki czemu HEAD ma jeden niewypchnięty commit.
- **fixture `threads.json`** – Wątki w dwóch stronach, tak jak emituje je `gh api graphql --paginate` (sklejone obiekty): strona 1 ma jeden wątek rozwiązany (odfiltrowany) i jeden otwarty od członka (zaufany); strona 2 ma jeden otwarty od obcego (niezaufany), co dowodzi, że strona 2 jest czytana.
- **fixture `reviews_pages.json`** – Dwie strony tak, jak emituje je `gh api --paginate` (sklejone tablice JSON). alice: CHANGES_REQUESTED, potem APPROVED, czyli zniesione i wykluczone. bob: CHANGES_REQUESTED tylko na stronie 2, czyli uwzględniony (dowód scalania stron). carol: CHANGES_REQUESTED, potem COMMENTED, czyli COMMENTED nie znosi żądania i carol jest uwzględniona.
- **fixture `runs.json`** – Workflow 1: starszy nieudany run zastąpiony nowszym udanym; workflow 2 nadal trwa.

### `plugins/docstyle/hooks/chat-style.sh`

- **nagłówek skryptu (limit 10 000 znaków)** – Claude Code zastępuje stdout hooka dłuższy niż 10 000 znaków ścieżką pliku i podglądem, dlatego `hooks.json` uruchamia ten skrypt raz na część: core, polish-a, polish-b.
- **nagłówek skryptu (plik flagi)** – `/docstyle:docstyle off` tworzy plik flagi, który wycisza wszystkie części; hook jest przy tym wywołaniem `SessionStart`.
- **sekcja `core`** – Reguły podstawowe są pobierane z sekcji „Core rules" pliku skilla, który jest jedynym źródłem prawdy.

### `plugins/docstyle/hooks/test/test-chat-style.sh`

- **pętla sprawdzania długości części** – Claude Code zamienia stdout hooka dłuższy niż 10 000 znaków na ścieżkę pliku i podgląd, dlatego każda część musi mieścić się w limicie.
