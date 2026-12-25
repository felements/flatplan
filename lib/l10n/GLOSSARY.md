# Translation glossary

The words FlatPlan uses for its domain, fixed per language, so that every
translation run (the `l10n-sync` skill in `.claude/skills/l10n-sync/`) and
every human translator says "vault" or "daily allowance" the same way on every
screen. The English column is how the app says it today; the domain meaning of
each term is in `doc/07_domain_glossary.md`.

How to use it:

- A cell gives the base form. Inflect it as the sentence needs (case, number,
  gender), but do not swap in a synonym for variety.
- A term the author changes here changes everywhere: the next run of the skill
  re-translates every key of that language that still uses the old word.
- A new language gets a column (and a row in "Form of address") when it is
  added; the author reviews both in that PR.
- `pt` is Brazilian Portuguese: it ships as `pt`, because gen-l10n refuses a
  regional file (`app_pt_BR.arb`) without a base one. `es` is written to read
  naturally in Spain and in Latin America alike.

## Terms

### Periods and budget

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Period | Период | Період | Období | Obdobie | Okres | Periodo | Zeitraum | პერიოდი | Periodo | Período | Dönem | The budget timeframe, usually a month. de: not *Periode*. |
| Next period | Следующий период | Наступний період | Další období | Ďalšie obdobie | Następny okres | Prossimo periodo | Nächster Zeitraum | შემდეგი პერიოდი | Siguiente periodo | Próximo período | Sonraki dönem | The sidebar button that creates the period after the current one. If it does not fit the 220 px sidebar, the layout is fixed, not the term. |
| Category | Категория | Категорія | Kategorie | Kategória | Kategoria | Categoria | Kategorie | კატეგორია | Categoría | Categoria | Kategori | |
| Mandatory | Обязательные | Обов’язкові | Povinné | Povinné | Obowiązkowe | Obbligatorie | Pflichtausgaben | სავალდებულო | Obligatorios | Obrigatórias | Zorunlu | Category scope: "Mandatory expense(s)", commitments such as rent. The adjective agrees with its noun (it *spese obbligatorie*, es *gastos obligatorios*, pt *despesas obrigatórias*); de says it as one noun (*Pflichtausgabe*, plural *Pflichtausgaben*). pl alternative: *Stałe* (fixed), rejected because a mandatory category need not be a fixed amount. |
| Optional | Необязательные | Необов’язкові | Nepovinné | Nepovinné | Opcjonalne | Facoltative | Optionale Ausgaben | არასავალდებულო | Opcionales | Opcionais | İsteğe bağlı | The other scope. The dashboard heading "Optional Living Pool" means the optional expenses; translate the meaning, not "pool". ru: not *Опциональные*. |
| Limit | Лимит | Ліміт | Limit | Limit | Limit | Limite | Limit | ლიმიტი | Límite | Limite | Limit | A category's optional spending cap ("Spending limit (optional)", "Limit: €300"). An income category's counterpart is "Expected amount". "Over the limit" uses this term (ru *сверх лимита*, cs *nad limit*). |
| Budget | Бюджет | Бюджет | Rozpočet | Rozpočet | Budżet | Budget | Budget | ბიუჯეტი | Presupuesto | Orçamento | Bütçe | "Total budget (plan)" card; the "Budget" bar of the category's budget scale. |
| Spent | Потрачено | Витрачено | Utraceno | Minuté | Wydano | Speso | Ausgegeben | დახარჯული | Gastado | Gasto | Harcanan | "Spent: €120 / Limit: €300", "Total spent (fact)". An income category says "Received" instead. |
| Remaining | Осталось | Залишилось | Zbývá | Zostáva | Pozostało | Rimanente | Verbleibend | დარჩენილი | Restante | Restante | Kalan | "Remaining: €180", "/ day left", "12 days remaining". Where a noun is needed: ru *Остаток*, uk *Залишок*, cs *Zbytek*, de *Rest*. |
| Over budget | Перерасход | Перевитрата | Přečerpáno | Prečerpané | Ponad budżet | Sforamento | Budgetüberschreitung | ბიუჯეტის გადაჭარბება | Exceso de gasto | Acima do orçamento | Bütçe aşımı | Dashboard card summing what each category spent beyond its own limit; also "€40 over budget" in a category's forecast. it: in a forecast phrase *Sforamento* is inflected into the sentence (*€40 di sforamento*), not used as a heading. |
| Income | Доход | Дохід | Příjem | Príjem | Przychód | Entrata | Einnahme | შემოსავალი | Ingreso | Receita | Gelir | Category type. The dashboard's "Incomes" section is the plural: Доходы, Доходи, Příjmy, Príjmy, Przychody, Entrate, Einnahmen, შემოსავლები, Ingresos, Receitas, Gelirler. pl: *Przychód*, not *Dochód* (the tax sense of net income). |
| Daily allowance | Дневной бюджет | Денний бюджет | Denní rozpočet | Denný rozpočet | Dzienny budżet | Budget giornaliero | Tagesbudget | დღიური ბიუჯეტი | Presupuesto diario | Orçamento diário | Günlük bütçe | A category option: what is left of the limit divided by the days left ("€25 / day left"). Not the travel per-diem sense: ru not *суточные*, de not *Tagegeld*. |
| Safe per shop | на покупку | на покупку | na nákup | na nákup | na zakupy | per acquisto | pro Einkauf | ერთ შენაძენზე | por compra | por compra | alışveriş başına | The cell is the "per shop" part; "safe" is phrased around it (ru *€60 можно на покупку*, cs *€60 bezpečně na nákup*, de *€60 sicher pro Einkauf*). A shop is one shopping trip at or above the category's big-purchase threshold (`basket` in the code); "usual shop" is the typical one. The small ones below the threshold are not "shops": see Small purchases. |
| Small purchases | Мелкие траты | Дрібні витрати | Drobné útraty | Drobné výdavky | Drobne wydatki | Piccole spese | Kleine Ausgaben | წვრილმანი ხარჯები | Pequeños gastos | Pequenos gastos | Küçük harcamalar | Payments below a daily-allowance category's big-purchase threshold; the budget scale keeps a reserve for them. |
| Template | Шаблон | Шаблон | Šablona | Šablóna | Szablon | Modello | Vorlage | შაბლონი | Plantilla | Modelo | Şablon | A period file used as the base for new periods. |
| Base currency | Основная валюта | Основна валюта | Základní měna | Základná mena | Waluta główna | Valuta principale | Hauptwährung | ძირითადი ვალუტა | Moneda principal | Moeda principal | Ana para birimi | A period's currency. The code itself (EUR, USD) is never translated. |
| Tag | Тег | Тег | Štítek | Štítok | Tag | Tag | Hashtag | ტეგი | Etiqueta | Tag | Etiket | A `#word` in a payment's comment ("Top tags"). de: *Hashtag*, because *Tag* is "day" and the app says *pro Tag* on every daily figure. |

### Payments

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Planned payment | Плановый платёж | Запланований платіж | Plánovaná platba | Plánovaná platba | Planowana płatność | Pagamento pianificato | Geplante Zahlung | დაგეგმილი გადახდა | Pago previsto | Pagamento planejado | Planlanan ödeme | A scheduled expense or income inside a category; ticked off when paid or received. Dialogs and list headings say "planned expense" / "planned income" (see Related terms). uk: *Запланований* (planned for this period) rather than *Плановий*, which reads as a regular scheduled instalment; low confidence, author to confirm. |
| Payment | Платёж | Платіж | Platba | Platba | Płatność | Pagamento | Zahlung | გადახდა | Pago | Pagamento | Ödeme | A recorded payment, spending or income ("3 payments" under a Stats point, "Mark as paid"). |
| Due date | Срок оплаты | Термін оплати | Datum splatnosti | Dátum splatnosti | Termin płatności | Scadenza | Fälligkeitsdatum | გადახდის ვადა | Fecha de vencimiento | Vencimento | Son ödeme tarihi | A planned payment's day: an exact date or a day of the month. de, in running text: *fällig am*. |
| Overdue | Просрочено | Прострочено | Po splatnosti | Po splatnosti | Po terminie | Scaduto | Überfällig | ვადაგადაცილებული | Vencido | Vencido | Gecikmiş | An unpaid planned payment past its due date in the current period. |

### Vaults and sync

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Vault | Хранилище | Сховище | Úložiště | Úložisko | Archiwum | Archivio | Archiv | საცავი | Archivador | Fichário | Arşiv | A named folder of period files: local, in a git repository, in an S3 bucket or on a WebDAV server. Every column uses a storage or filing word, never a safe or strongbox (*Сейф*, *Trezor*, *Sejf*, *Tresor*, *Bóveda*, *Cofre*, *Kasa*): FlatPlan does not encrypt a vault, and the word must not promise it. ru and uk take the word Obsidian's interface uses for the same folder-of-files idea. It stays distinct from Folder and Repository: de *Archiv*, es *Archivador*, pt *Fichário* are filing words, not *Ordner* / *Carpeta* / *Pasta*; tr *Arşiv*, because *Depo* is Repository. pl *Archiwum* and de *Archiv* match it *Archivio* and tr *Arşiv*; they replace *Magazyn* (a warehouse) and *Ablage* (a filing tray) from the first draft, flagged for the author. |
| Remove (a vault) | Убрать | Вилучити | Odebrat | Odstrániť | Usunąć | Rimuovere | Entfernen | ამოშლა | Quitar | Remover | Kaldırmak | Takes the vault off the list; a local folder and a remote repository keep their files, so the word must not promise a deletion where the language has a milder one (ru not *Удалить*, uk not *Видалити*, es not *Eliminar*, pt not *Excluir*, tr not *Silmek*). |
| Sync / Synced | Синхронизация / Синхронизировано | Синхронізація / Синхронізовано | Synchronizace / Synchronizováno | Synchronizácia / Synchronizované | Synchronizacja / Zsynchronizowano | Sincronizzazione / Sincronizzato | Synchronisierung / Synchronisiert | სინქრონიზაცია / სინქრონიზებულია | Sincronización / Sincronizado | Sincronização / Sincronizado | Senkronizasyon / Senkronize edildi | The noun, then the status ("Synced 5 min ago"). The "Sync now" button: ru *Синхронизировать*, cs *Synchronizovat*, de *Jetzt synchronisieren*. |
| Offline | Нет связи | Немає зв’язку | Bez připojení | Bez pripojenia | Brak połączenia | Offline | Offline | კავშირი არ არის | Sin conexión | Sem conexão | Çevrimdışı | Sync status when the server cannot be reached ("Offline · 2 changes pending"). ru/uk/ka say "no connection" rather than "no network": the network may be up while the server is not. |
| Token | Токен | Токен | Token | Token | Token | Token | Token | ტოკენი | Token | Token | Token | An access token the user creates on GitHub, GitLab or Gitea / Forgejo. The provider's own names for it stay English, as its page shows them ("Personal access token", "Fine-grained token", "Legacy token"); in running text the type stays a Latin word beside the term (ru *токен типа legacy*, cs *token typu fine-grained*, de *Legacy-Token*). tr formal alternative: *erişim belirteci*. |
| Repository | Репозиторий | Репозиторій | Repozitář | Repozitár | Repozytorium | Repository | Repository | რეპოზიტორი | Repositorio | Repositório | Depo | A git repository on the server. it, de: the English word developers use. |
| Branch | Ветка | Гілка | Větev | Vetva | Gałąź | Branch | Branch | ბრენჩი | Rama | Branch | Dal | A git branch. it, de, pt keep the English word developers use; ka *ბრენჩი* is the developers' word (formal: *განშტოება*). |
| Folder | Папка | Папка | Složka | Priečinok | Folder | Cartella | Ordner | საქაღალდე | Carpeta | Pasta | Klasör | A folder on disk or inside a repository. uk: *Папка*, as Windows and macOS say; *Тека* is the purist alternative. |
| Conflict copy | Конфликтная копия | Конфліктна копія | Konfliktní kopie | Konfliktná kópia | Kopia konfliktowa | Copia in conflitto | Konfliktkopie | კონფლიქტური ასლი | Copia en conflicto | Cópia em conflito | Çakışan kopya | A second file of a period: the losing side kept when both sides changed a file (`<name>.conflict-<stamp>.yaml`), or a sync client's own copy. The app says just "copy" ("Copy of …", "View copies"): use the noun of this row without its adjective. The file name itself is never translated. |
| Certificate | Сертификат | Сертифікат | Certifikát | Certifikát | Certyfikat | Certificato | Zertifikat | სერტიფიკატი | Certificado | Certificado | Sertifika | The TLS certificate of a self-hosted server that the system does not trust. The user trusts one once, by its fingerprint ("Trust this certificate?", "Trusted certificate", "SHA-256: …"); the fingerprint and the subject are shown as the server gave them, untranslated. |

### S3 and WebDAV

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Bucket | Бакет | Бакет | Bucket | Bucket | Bucket | Bucket | Bucket | ბაკეტი | Bucket | Bucket | Bucket | S3's container for files. The English word is what the storage services' own pages use; ru, uk and ka write it in their alphabet. pl: not *Zasobnik* (Google's word only). |
| S3-compatible storage | S3-совместимое хранилище | S3-сумісне сховище | Úložiště kompatibilní s S3 | Úložisko kompatibilné s S3 | Magazyn danych zgodny z S3 | Spazio di archiviazione compatibile con S3 | S3-kompatibler Speicher | S3-თან თავსებადი საცავი | Almacenamiento compatible con S3 | Armazenamento compatível com S3 | S3 uyumlu depolama | The vault kind, only in the kind chooser and the vault list. In running text the app says "the S3 server", so ru, uk, cs, sk and ka never have two meanings of their word for Vault in one sentence. |
| Endpoint | Эндпоинт | Ендпоінт | Koncový bod | Koncový bod | Punkt końcowy | Endpoint | Endpunkt | ენდპოინტი | Punto de conexión | Endpoint | Uç nokta | The address of an S3 server, a field of the form. es: AWS's own Spanish term. |
| Region | Регион | Регіон | Region | Región | Region | Regione | Region | რეგიონი | Región | Região | Bölge | Where a bucket lives (`eu-central-1`); the value is never translated. |
| Addressing | Адресация | Адресація | Adresování | Adresovanie | Adresowanie | Indirizzamento | Adressierung | დამისამართება | Direccionamiento | Endereçamento | Adresleme | The S3 form's choice between the next two rows. |
| Path style | Бакет в пути | Бакет у шляху | Bucket v cestě | Bucket v ceste | Bucket w ścieżce | Bucket nel percorso | Bucket im Pfad | ბაკეტი ენდპოინტის შემდეგ | Bucket en la ruta | Bucket no caminho | Bucket URL yolunda | The bucket name follows the endpoint (`endpoint/bucket`). Says what it does, because the services' term has no settled translation. The same words in the label, the help, the location line and the errors; in a sentence, in quotation marks when it names the choice (ru *Выберите «Бакет в пути»*). |
| Virtual-hosted style | Бакет в имени хоста | Бакет в імені хоста | Bucket v názvu hostitele | Bucket v názve hostiteľa | Bucket w nazwie hosta | Bucket nel nome host | Bucket im Hostnamen | ბაკეტი ჰოსტის სახელში | Bucket en el nombre de host | Bucket no nome do host | Bucket ana makine adında | The bucket name comes in front of the host name (`bucket.endpoint`). As the row above. |
| Access key ID | ID ключа доступа | ID ключа доступу | ID přístupového klíče | ID prístupového kľúča | ID klucza dostępu | ID chiave di accesso | Zugriffsschlüssel-ID | წვდომის გასაღების ID | ID de clave de acceso | ID da chave de acesso | Erişim anahtarı kimliği | The public half of an S3 key; de, it, es, pt and tr as in AWS's own translation. "Access key" is the same words without "ID"; where the app says just "key", so does the translation. |
| Secret access key | Секретный ключ доступа | Секретний ключ доступу | Tajný přístupový klíč | Tajný prístupový kľúč | Tajny klucz dostępu | Chiave di accesso segreta | Geheimer Zugriffsschlüssel | წვდომის საიდუმლო გასაღები | Clave de acceso secreta | Chave de acesso secreta | Gizli erişim anahtarı | The secret half of an S3 key. |
| Lifecycle rule | Правило жизненного цикла | Правило життєвого циклу | Pravidlo životního cyklu | Pravidlo životného cyklu | Reguła cyklu życia | Regola del ciclo di vita | Lebenszyklusregel | სასიცოცხლო ციკლის წესი | Regla de ciclo de vida | Regra de ciclo de vida | Yaşam döngüsü kuralı | A bucket setting that deletes files after some time. "Expire" means that the rule deletes them: say so (ru *удаляет*, de *löscht*). |
| Marker file | Файл-маркер | Файл-маркер | Označovací soubor | Označovací súbor | Plik znacznika | File marcatore | Markierungsdatei | მარკერის ფაილი | Archivo marcador | Arquivo marcador | İşaret dosyası | The small hidden file FlatPlan keeps in an S3 or WebDAV folder to know it is the vault's own. Its name (`.flatplan-vault…`) is never translated. |
| App password | Пароль приложения | Пароль застосунку | Heslo aplikace | Heslo aplikácie | Hasło aplikacji | Password per l'app | App-Passwort | აპის პაროლი | Contraseña de aplicación | Senha de aplicativo | Uygulama parolası | A password made for one app on Nextcloud and similar servers. The labels of Nextcloud's page stay English, as style rule 4 asks ("Create new app password"). |
| Weak version | Ненадёжная версия | Ненадійна версія | Nespolehlivá verze | Nespoľahlivá verzia | Niepewna wersja | Versione non affidabile | Unzuverlässige Version | არასაიმედო ვერსია | Versión poco fiable | Versão não confiável | Güvenilir olmayan sürüm | A WebDAV version tag that the server itself marks as provisional. "Weak" is the protocol's word and says nothing to a user: translate the meaning. |

### Navigation

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Dashboard | Обзор | Огляд | Přehled | Prehľad | Przegląd | Panoramica | Übersicht | მიმოხილვა | Resumen | Painel | Özet | The period screen. The sidebar labels it "Today" (see Related terms); "Dashboard" is its name in menus and docs. |
| Stats | Статистика | Статистика | Statistiky | Štatistiky | Statystyki | Statistiche | Statistik | სტატისტიკა | Estadísticas | Estatísticas | İstatistikler | The sidebar page with the per-period charts. |
| Settings | Настройки | Налаштування | Nastavení | Nastavenia | Ustawienia | Impostazioni | Einstellungen | პარამეტრები | Ajustes | Configurações | Ayarlar | es: *Ajustes* (shorter; Latin American apps also say *Configuración*). |

### Related terms the screens use

| en | ru | uk | cs | sk | pl | it | de | ka | es | pt (Brazilian Portuguese) | tr | Notes |
|----|----|----|----|----|----|----|----|----|----|---------------------------|----|-------|
| Today | Сегодня | Сьогодні | Dnes | Dnes | Dziś | Oggi | Heute | დღეს | Hoy | Hoje | Bugün | The sidebar item that opens the period covering today. pl: *Dziś* is shorter than *Dzisiaj*. |
| Expense | Расход | Витрата | Výdaj | Výdavok | Wydatek | Spesa | Ausgabe | ხარჯი | Gasto | Despesa | Gider | Category type; "Mandatory expenses", "Planned expenses". Plural: Расходы, Витрати, Výdaje, Výdavky, Wydatki, Spese, Ausgaben, ხარჯები, Gastos, Despesas, Giderler. |
| Planned expense | Плановый расход | Запланована витрата | Plánovaný výdaj | Plánovaný výdavok | Planowany wydatek | Spesa pianificata | Geplante Ausgabe | დაგეგმილი ხარჯი | Gasto previsto | Despesa planejada | Planlanan gider | "New planned expense", "Planned expenses"; "Planned incomes" pairs the same adjective with Income. uk: see Planned payment. |
| Earned | Получено | Зароблено | Vyděláno | Zarobené | Zarobiono | Guadagnato | Eingenommen | შემოსული | Ingresado | Recebido | Kazanılan | The income line on the Stats chart, beside "Spent". |
| Plan / Fact | План / Факт | План / Факт | Plán / Skutečnost | Plán / Skutočnosť | Plan / Wykonanie | Previsto / Effettivo | Plan / Ist | გეგმა / ფაქტი | Previsto / Real | Previsto / Realizado | Plan / Gerçekleşen | The "(plan)" / "(fact)" marks on the dashboard cards; "Actual spending" is the fact side (ru *Фактические расходы*, cs *Skutečné výdaje*, de *Tatsächliche Ausgaben*). de: *Soll / Ist* is the accountants' pair; *Plan / Ist* reads easier. |
| Free money | Свободные деньги | Вільні кошти | Volné peníze | Voľné peniaze | Wolne środki | Disponibile | Frei verfügbar | თავისუფალი თანხა | Dinero disponible | Saldo livre | Kullanılabilir para | Dashboard card: income received minus planned expenses. |
| Carry over | Перенести | Перенести | Přenést | Preniesť | Przenieść | Riportare | Übertragen | გადატანა | Trasladar | Transferir | Devretmek | Period rollover: categories and recurring planned payments are carried over into the next period; one-off payments and spending are not. |

## Form of address

Impersonal wording wherever a button or label allows it: name the action or the
thing ("Сохранить", "Uložit", "Speichern"), not an order to the user
("Сохраните"). Where a sentence must address the user, use:

| Locale | Form | "Create a new vault." |
|--------|------|------------------------|
| `ru` | вы (lower case) | Создайте новое хранилище. |
| `uk` | ви | Створіть нове сховище. |
| `cs` | vy | Vytvořte nové úložiště. |
| `sk` | vy | Vytvorte nové úložisko. |
| `pl` | ty | Utwórz nowe archiwum. |
| `de` | du | Lege ein neues Archiv an. |
| `it` | tu | Crea un nuovo archivio. |
| `ka` | თქვენ | შექმენით ახალი საცავი. |
| `es` | tú | Crea un archivador nuevo. |
| `pt` | você | Crie um novo fichário. |
| `tr` | siz | Yeni bir arşiv oluşturun. |

A new language gets its row by the same rule: the form local consumer
finance apps use.

## Style rules

1. **Placeholders and ICU syntax stay untouched.** `{path}` stays `{path}`:
   never translated, renamed or dropped, inside plural and select branches too.
   In `{count, plural, one{…} other{…}}` only the text inside the branches is
   translated; `plural`, `select`, the case names and `=0`-style keys stay as
   they are.
2. **Plural categories per language** (whole numbers): `ru`, `uk`, `pl` →
   one, few, many, other; `cs`, `sk` → one, few, other; every other language →
   one, other. Never use `=1` together with `one` in one plural: gen-l10n keeps
   only one of them, and Russian or Ukrainian 21 ("21 день") then takes the
   wrong form. In `ru`, `uk` and `pt` the `one` branch always shows the count
   (`one{{count} день}`), never a literal "1" or a word for it: `one` also
   covers 21, 31, 101 in `ru` and `uk`, and 0 in `pt`. The check fails on
   both.
3. **Brand names are never translated or transliterated**: FlatPlan, GitHub,
   GitLab, Gitea, Forgejo (no «Гитхаб»). `cs`, `sk` and `pl` may add the case
   ending they normally give a foreign name (*na GitHubu*, *na GitHubie*);
   `ka` writes its case ending or postposition after a hyphen, as Georgian
   apps and banks do (*GitHub-ზე*, *FlatPlan-ის*, *GitLab-მა*), and leaves the
   nominative bare; `tr` writes its suffix after an apostrophe, as Turkish
   spelling asks of every proper name (*GitHub'da*, *FlatPlan'ın*,
   *GitLab'a*); `ru`, `uk`, `es` and `pt` leave the name unchanged.
4. **Text quoted from a provider's page stays English**, exactly as the page
   shows it, so the user can find it there: menu paths ("User settings →
   Access → Personal access tokens"), permission names ("Contents: Read and
   write", `write:repository`), field labels in quotes.
5. **No exclamation marks.**
6. **Sentence case where the language uses it**: only the first word and
   proper nouns capitalized, even where the English UI still uses Title Case
   ("Edit Period" → "Изменить период", "Upravit období"). German capitalizes
   nouns as always; Georgian has no capital letters; Turkish capitalizes `i`
   as `İ` (*İstatistikler*).
7. **Amounts, dates and counts come only from placeholders.** The app formats
   them for the language; a translation never adds, moves or spells out a
   figure or a currency sign. The percent sign is the translation's own:
   `cs`, `sk`, `de` and `es` put a no-break space before it (`{share} %`),
   `tr` writes it first (`%{share}`), the others as English does. No article,
   ending or suffix may depend on the value (it *il {date}* breaks on "8
   ago"): use a colon or a noun that carries the grammar (tr *{date}
   tarihinde*).
8. **Never shorten a translation to fit a layout.** An overflow is fixed in
   the layout (wrapping, `Flexible`, an ellipsis with a tooltip).
9. **The language's own quotation marks**: `ru`, `uk`, `es`, `it` «…»;
   `cs`, `sk`, `de`, `ka` „…“; `pl` „…”; `pt`, `tr` “…”. The ellipsis is
   one character, "…", as in English.
10. **Letters**: `ru` writes ё where it belongs (*платёж*, *ещё*); `uk` writes
    the apostrophe as ’ (U+2019): *обов’язкові*, *зв’язку*.
11. **Text that stays English is not translated**: the AI stats file, commit
    messages and token names created on a provider, log lines, and user data
    (category names, comments, vault names).
12. **Dashes**: where English sets a clause off with an em dash, `ru`, `uk`,
    `pl`, `it`, `ka` and `pt` do the same (" — "); `cs`, `sk`, `de` and `tr`
    use an en dash with spaces (" – "); `es` takes a comma, a colon or a
    semicolon, because a Spanish *raya* opens and closes an aside.
