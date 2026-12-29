# Устройство кода компилятора

История: здесь описан компилятор на C++ (`compiler/`, `runtime/`). Он удалён 29 ноября 2026 года
(последний коммит с ним — `104e64c0`); компилятор теперь — `compiler/` на tz (до 29 ноября — `self/`; ниже
`self/` — его прежнее имя, `compiler/` — прежний C++).

План переделки, принят 25 октября 2026 года.

Переделка сделана 25–26 октября: код разложен по трём деревьям — `compiler/` (C++), `runtime/` (C) и
`library/` (tz), темы библиотеки в них называются одинаково; `Sema` и `CodeGen` разрезаны на проходы
и маленькие классы, темы подключены через `Feature`. Поведение не менялось: все тесты проходят как
до переделки. Где что лежит сейчас и что из плана ещё не так — раздел «Сейчас»; разделы после него —
цель, как она была задумана.

## Зачем

Код вырос до 102 тысяч строк C++, и путь от файла `.tz` до exe по нему не прочитать:

- `Sema` — один класс на 634 метода и 145 полей общего состояния, разложенный по 50 файлам;
  `sema.cpp` — 5339 строк;
- `CodeGen` — такой же, на 472 метода и 173 поля;
- библиотека подключена цепочками `if (isGlobalName(..., "Math"))` в `Sema::checkCall` и
  `enum Builtin` на ~500 значений в `ast.h`, по которому `CodeGen` делает `switch`;
- конвейер есть, но спрятан: `driver.cpp` зовёт `Sema::check`, а тот внутри по очереди объявляет,
  выводит типы возврата, проверяет тела, делает копии generics и проверяет программу целиком;
- самые большие файлы: `sema.cpp` 5339, `parallel.cpp` 4674, `fs.c` 4390, `overflow.cpp` 4099,
  `stream.tz` 3989, `parser.cpp` 3670, `codegen.cpp` 3420, `codegen_cycles.cpp` 3337 строк.

## Коротко

- **Конвейер проходов.** `checkProgram` (`compiler/pipeline/check_program/`) и
  `BuildCommand::buildProgram` (`compiler/cli/build/build_command/`) — весь путь от файла до exe: по проходу на несколько строк. Проход — класс с `run`.
- **Три дерева по виду кода.** `compiler/` — весь C++ (`tz.exe`), `runtime/` — весь C (`tzrt.lib`,
  `tzrt.bc`, `tzcrypto.lib`), `library/` — весь код на tz (`bin/lib`).
- **Библиотека — темы.** Всё, что программа берёт из глобального имени или модуля (`Math`,
  `node:crypto`, `Date`…), — тема с одним именем во всех деревьях: проверка в
  `compiler/semantic/library/<тема>/`, построение IR в `compiler/lower/library/<тема>/`, справочники
  без проверки в `compiler/program/library/<тема>/`, рантайм на C в `runtime/library/<тема>/`, код на
  tz в `library/<тема>/`. Проходы конвейера не знают имён тем; внутри движка части зовут
  проверяльщики тем прямо (`Feature` убран 9 ноября).
- **Движок типов — `compiler/semantic/`.** Объявления, вывод, проверка тел и библиотека — один
  движок; снаружи его подключают только через фасад `SemanticExternalFacade`
  (`semantic/semantic_external.h`). Хранилище движка `semantic_state/` закрыто.
- **Каждый класс — в своей папке.** Маленькие классы вместо `Sema` и `CodeGen`.
- **Ошибки — значения.** Найденное — `std::vector<Diagnostic>`. Шаг проверки отдаёт `Result` из
  `Diagnostics::take()`: `ok()` — ничего не найдено, `err` — всё найденное, ошибка это или
  подсказка, говорит `Diagnostic::kind`; `checkProgram` и `buildProgram` отдают `Result<…, std::vector<Diagnostic>>` через `ok` и `err`,
  как в neverthrow. Класса `Errors` нет (11 ноября).
- **У каждой проверки свой список найденного** (12 ноября). `Diagnostics` — стек списков:
  `error()` пишет в верхний, `pushList(route)` кладёт свой, `popList()` снимает и отдаёт его туда,
  куда сказано при входе: `PARENT` — в список ниже (часть внешней проверки), `PROGRAM` — сразу в
  итог программы (чужая функция по требованию, верх другого модуля: ошибки — её, откуда бы её ни
  спросили), `DISCARD` — выбросить (проба: копия тела, пробный разбор), `OWNER` — забирает хозяин
  (экземпляр обобщённого, поздний класс). Глушения, перехвата и счётчиков «до и после» нет:
  «провалилась ли проверка» — есть ли ошибка в её списке. Провал экземпляра, сообщённый внутри
  пробы, сообщается ещё раз на первом настоящем вызове (`InstanceRecord::isReported`).

## Правила кода

То, что решено при переделке:

- **Каждый класс — в своей папке**, названной как класс: `ExprChecker` — это
  `expr_checker/expr_checker.h` и `expr_checker.cpp`. У класса из одних данных — только `.h`.
  Папки без файлов (`bodies/`, `ast/`, `semantic/library/crypto/`) только собирают классы в группы.
  Модуль на C — так же: `runtime/core/string/string.c` и его `.h`.
- **`#include` — от корня репозитория:** `"compiler/check/sema/sema.h"`,
  `"runtime/core/tzrt/tzrt.h"`.
- **Класс — одна работа.** Если в описании класса нужно «и», это два класса. Файл класса —
  до ~400 строк; больше — значит, внутри два класса.
- **Папки проходов без номеров**: порядок записан в `check_program.cpp` и `build_command.cpp`.
- **Заголовок подключает только то, без чего не обойтись**, остальное — объявления
  (`class Type;`). `#include` — одним блоком, без пустых строк: свой заголовок, файлы проекта,
  системные.
- **Тела `if`, `else`, `for`, `while` — всегда в фигурных скобках.**
- **Перед итоговым `return` функции — пустая строка**, если до него есть другой код.
- **Форматирование** — `.clang-format` в корне: стиль LLVM, строки до 100 знаков,
  `InsertBraces`, `IncludeBlocks: Merge`, без комментариев у `namespace`. Пустую строку перед
  `return` он не ставит — её ставим сами.
- **Имена и отступы** — как сейчас.
- **Комментариев нет** (решено 26 октября) — ни в C++, ни в C, ни в tz, ни в генераторах таблиц и
  CMake. Исключение — уведомление о лицензии WHATWG в `cjk_tables.h`: его требует сама лицензия.
- **Ошибки проходов копятся** (решено 26 октября). Конвейер останавливают только ошибки разбора
  (`LoadPass`); ошибки `declare` … `whole_program` собираются вместе, и одна сборка показывает все,
  как tsc: в файле с `a` дважды в классе (`DeclarePass`) и `return "x"` из функции, которая отдаёт
  `int` (`CheckPass`), видны обе ошибки сразу.

## Верхний уровень

```
compiler/         весь C++ → tz.exe
  cli/            команды tz: разбор аргументов, build, run, init, add, port, licenses
  pipeline/       checkProgram и настройки сборки; buildProgram — в cli/build/build_command/
  program/        что идёт по конвейеру
  load/ pipeline/check_program/ (прогоны declare … overflow) parallel/ memory/ lower/
  optimize/ emit/ link/                                                       проходы
  semantic/       движок типов, снаружи — только фасад semantic_external.h
  interprocedural/ проверки по всей программе после движка: потоки значений, переполнение
  packages/       package.json, package-lock.json, JSR, git, tz port
runtime/          весь C → tzrt.lib, tzrt.bc, tzcrypto.lib
  core/           рантайм языка: память, строки, массивы, async, потоки
  library/        C-часть тем: <тема>/<модуль>/
library/          весь tz → bin/lib: <тема>/*.tz
editors/          vscode/ — расширение VS Code; types/ — объявления для будущего плагина tsserver
self/             компилятор на tz, пробный (порт compiler/load): main.tz — только запуск
                  команды: слово `load` — LoadCommand, `names` — NamesCommand, `scopes` —
                  ScopesCommand, `types` — TypesCommand, иначе SyntaxCommand (имя программы,
                  текст usage и код выхода 2 — в cli/const/cli.const.tz);
                  cli/types/types-command/ — TypesCommand: `tzparse types <main.tz>` после
                  привязки имён печатает под каждым модулем программы объявления верхнего
                  уровня с их типами (`3:5 list: int[]`, `60:10 add: (int, int) => int`);
                  cli/scopes/scopes-command/ — ScopesCommand: `tzparse scopes <main.tz>`
                  после загрузки и связывания модулей привязывает имена в коде и печатает
                  под каждым модулем программы каждое использование имени: место, имя и
                  куда оно ведёт (`36:12 price -> variable 33:14`, `-> import lib.tz:unit`,
                  `-> global`); ошибки связывания и областей — в одном списке по порядку
                  текста;
                  cli/program-report/ — ProgramReport: общее для команд над программой —
                  неверный вызов, вход не `.tz`, файл не читается, печать ошибок файлов;
                  hasFailed() — было ли что-то из этого;
                  cli/program-source/ — ProgramSource.load(главный файл): запускает
                  загрузчик с папкой библиотеки `lib` рядом с исполняемым файлом;
                  cli/names/names-command/ — NamesCommand: `tzparse names <main.tz>` читает
                  программу и связывает имена модулей; печатает под каждым модулем, что он
                  объявляет (declared), экспортирует и импортирует, у каждого имени —
                  объявление, к которому оно ведёт (`import edge -> base.tz:side`); при
                  ошибках загрузки или разбора связывание не запускается;
                  cli/load/load-command/ — LoadCommand: `tzparse load <main.tz>` читает
                  программу загрузчиком и печатает в stdout модули по порядку (модуль после
                  тех, кого он импортирует), под каждым — его файл объявлений и куда ведёт
                  каждый импорт (`"./a.tz" 28 -> a.tz`, package, json, missing), в
                  stderr — ошибки всех файлов программы; вход не `.tz` и файл, который не
                  читается, — строка `tzparse: …` и код выхода 1;
                  cli/syntax/ — как compiler/cli/syntax/: syntax-command/
                  (SyntaxCommand: `tzparse <режим> <file.tz | @list> [repeat]`, режимы
                  tokens|tree|check|time|hold|read, enum SyntaxMode; check — ошибки разбора
                  для человека в stderr и код выхода 1; файл `X.d.tz`, рядом с которым лежит
                  модуль `X.tz`, читается как файл объявлений, как в компиляторе; в списке
                  такие файлы идут после остальных) и
                  ast-dump/ (Dumper: дерево текстом для сверки; части — в
                  parts/: StatementDumper, DeclarationDumper, ExpressionDumper,
                  TypeDumper, DeclarationFileDumper, ModuleDumper, LineDumper (строки и
                  отступы), TextDumper (кавычки и флаги));
                  program/ast/ — дерево разбора: типы узлов — в types/ast.types.<группа>.tz
                  (span, types, expressions, patterns, statements, functions, classes — там же
                  type alias, enum и ручка из C (HandleDecl: `declare class X {}`),
                  modules — там же SourceFile, declarations —
                  DeclarationFile: файл объявлений `.d.tz` (docs/modules.md, раздел 7) —
                  items (типы и функции без тел), imports, exports и classes: DeclaredClass
                  с членами DeclaredMember (поле, метод или конструктор без тела); группы
                  ссылаются друг на друга по кругу); program/source-lines/ — SourceLines:
                  строки одного текста
                  (начала строк, двоичный поиск): placeOf(смещение) → SourcePlace { line,
                  column } с единицы, столбец — в символах, а не в байтах; lineTextAt — текст
                  строки; indentTo — отступ до места, табуляции строки сохранены;
                  diagnostic/ — коды ошибок (code.tz: enum Code, значения "TZ1101") и
                  их тексты (message.tz: messageText — подстановка {expected}/{found} (вид
                  токена) и {word}/{other}/{path} (слова из исходника); текст говорит, что не
                  так, почему и как написать, с примером из кода пользователя;
                  таблица kMessages: Record<Code, Message> — в const/message.const.tz, типы
                  Details, Message и SourceError { code, loc, details } — одна ошибка лексера
                  или парсера — в types/message.types.tz; коды 10xx — лексер и
                  escape-последовательности, 17xx — файлы объявлений, 20xx — загрузка
                  программы: путь импорта и поиск файла, встроенные модули, 21xx — имена
                  между модулями: экспорт и импорт, 22xx — части `partial class`, 23xx —
                  имена в коде: не найдено, объявлено дважды, прочитано до объявления);
                  diagnostic/error-printer/ —
                  ErrorPrinter: ошибки одного файла как `путь:строка:столбец: error TZ1221:
                  текст`, под ним строка исходника и `^` под местом (ошибка в конце файла
                  показывается в конце последней строки с текстом; широкий символ — иероглиф,
                  эмодзи — занимает под указателем две позиции, комбинируемый знак — ни одной);
                  load/parser/open-blocks/ — OpenBlocks: после разбора дополняет ошибки о
                  скобках: в «expected '}'», «expected ')'» и «expected ']'» ставит строку,
                  где блок или список начался; если фигурных скобок не хватает и какая-то
                  строка стоит левее своего блока, заменяет следствия одной ошибкой TZ1140 в
                  этом месте; `else` без `}` перед ним — одна ошибка TZ1144 со строкой блока
                  `if`, без второй о несошедшихся скобках;
                  load/loader/ — Loader: программа от главного файла (new Loader(путь,
                  папка библиотеки).run() → LoadResult { program, unreadable }); части
                  — в parts/: ModuleLoader (обход модулей и их связи), FileLoader (файлы
                  программы, пути и ключи), LibraryLoader (модули библиотеки, неявные
                  импорты, встроенные объявления). Обход в глубину по import и
                  `export … from` в порядке текста: файл открыт (прочитан и разобран) один
                  раз — таблица byFile по полному пути, в Windows без учёта регистра;
                  состояния New / Loading / Loaded, так что круг импортов не зацикливает;
                  модуль попадает в order после всех, кого импортирует, главный — последним;
                  рядом с `x.tz` берётся `x.d.tz`; ошибки загрузки встают в список ошибок
                  файла по месту пути импорта; пока идёт обход, модуль — OpenModule
                  (types/loader.types.tz), готовый — Module. Модуль библиотеки
                  (`node:events`, `tz:http`…) читается из папки библиотеки один раз по
                  имени, разбирается как код библиотеки; модуль из нескольких файлов
                  (`node:stream`) склеивается в один текст, границы файлов — в
                  SourceText.pieces, по ним ErrorPrinter печатает путь и строку своего
                  файла. Модуль, который компилятор держит внутри себя (`node:path`,
                  `node:os`, `tz:io`), известен по файлу объявлений библиотеки
                  (library/path/path.d.tz…): запись таблицы с файлом `.d.tz` открывается как
                  модуль только из объявления (Module.isDeclarationOnly) — его items и
                  imports взяты из файла объявлений, классы — в Module.declared, и всё
                  объявленное экспортируется; так импорт из такого модуля проверяется как
                  любой другой. Глобальные объекты (`console`, `Math`, `JSON`, `String`, `Array`, `Number`, `Map`, `Promise`, `Date`, `Result`, `Iterator`, `RegExp`, `Object`, `ArrayBuffer`, типизированные массивы, `DataView`, `TextEncoder`, `TextDecoder`, `Buffer`, `performance`, `process`, `decimal`, `Boolean`, `Json`, `Reflect`, `WeakRef`, `crypto`, `globalThis`) и функции (`parseInt`, `parseFloat`, `ok`, `err`, `embedBytes`, `embedText`, `setTimeout` и остальные таймеры, `encodeURI` и остальные три) и члены встроенных типов (`interface string`, `interface Array<T>`, числа — `interface int`, `interface double`, `Map<K, V>`, `Set<T>`, `Promise<T>`, `Date`, `Result<T, E>`, `Generator<T, R, N>`, `RegExp`, `RegExpMatchArray`: library/string, array, number, map, promise, date, result, iterator, regexp, object; байты — library/bytes: bytes.d.tz с общим `TypedArray<E, Self>` для десяти массивов, encoding.d.tz, embed.d.tz; library/buffer/buffer.d.tz; library/timers/timers.d.tz; library/process/process.d.tz; library/decimal, boolean, uri, weakref, reflect, crypto/crypto_global.d.tz) и служебные типы, которые пишутся на самом tz (`Exclude`, `Extract`, `NonNullable`, `ReturnType`, `Parameters` — library/utility; псевдонимы `Ok`, `Err`, `Iterator`, `IterableIterator`, `AsyncIterator`…, `RegExpExecArray`, `ReadonlyArray`, `ReadonlyMap`, `ReadonlySet`, `PromiseLike` — рядом со своим типом; `number`, `TemplateStringsArray` — рядом со своим типом; `Record`, `InstanceType`, `Capitalize` и другие операции над строками остаются именами самого компилятора в таблице global-names) описаны так
                  же — library/console/console.d.tz, math, json: интерфейс с методами и
                  константа этого типа; записи таблицы с доступом Global загружаются всегда,
                  лежат в Program.globals, и всё, что они объявляют, — глобальные имена (в
                  выводе команд этих модулей нет). Пространство имён (`Bit`, `Intl`, `NodeJS`) — тоже файл объявлений (library/math/bit.d.tz, intl/intl.d.tz, timers/nodejs.d.tz): запись таблицы с полем `namespace`; типы файла зовутся с именем пространства впереди (`Intl.NumberFormat`, `Bit.Wrap32`), его значения — члены пространства (`Bit.rotateLeft32`), а тип, которого в файле нет, — TZ2302. Модуль node, который отдаёт глобальное имя (`node:buffer` — `Buffer`), — файл объявлений с одним `export { Buffer } from "tz:global/buffer"` (library/buffer/node_buffer.d.tz): имя из импорта и глобальное — одно объявление; по своему имени глобальный модуль виден только коду библиотеки (программе — TZ2010), и только библиотеке разрешён `export … from` встроенного модуля. `node:process` (library/process/node_process.d.tz) отдаёт поля `process` по имени: `export declare const argv: Process["argv"]`. Потоки `process.stdin` / `stdout` / `stderr` объявлены отдельно (library/process/process_streams.d.tz, модуль `tz:process/streams`) и приходят в программу только по упоминанию — записи kLibraryMembers, как `Intl.Locale`: иначе библиотека потоков (около 4800 строк) загружалась бы в каждую программу. В интерфейсах библиотеки метод может
                  иметь свои параметры типа (`max<N extends MathNumber>(...values: N[]): N`,
                  ObjectTypeField.typeParams); в коде программы это по-прежнему TZ1328.
                  То, что создаётся через `new` (`Map`, `Set`, `WeakRef`, `Date`, `Promise`,
                  `RegExp`, `ArrayBuffer`, типизированные массивы, `DataView`, `TextEncoder`,
                  `TextDecoder`, сервисы `Intl`), описано не интерфейсом, а
                  `export declare class`: конструкторы — подписи `constructor(…)`,
                  статическое — `static`; объявленный класс библиотеки может иметь
                  `extends` (DeclaredClass.base; в `.d.tz` программы — TZ1705): десять
                  типизированных массивов продолжают абстрактный `TypedArray<E, Self>`, а
                  `Buffer` — `Uint8Array`, его конструктор `private`. Так же, классом с
                  `private constructor()`, описано то, что программа получает только от
                  библиотеки и сама не создаёт: `Timeout`, `Immediate`, `cstring`, `Hash`,
                  `Hmac`, `Cipheriv`, `Decipheriv`, `KeyObject`, `Sign`, `Verify`, `ECDH`,
                  `X509Certificate`, `Stats`, `Dirent`, `Interface` (readline),
                  `Intl.Segments`, `FatalTextDecoder`, `StdoutStream`: класс — отдельный
                  тип, литерал с теми же полями за него не сойдёт. `interface` остаётся
                  для того, что пишут литералом (настройки, ошибки), для членов встроенных
                  видов (`string`, `int`, `Array<T>`) и для типов глобальных значений
                  (`Console`, `Math`, `…Constructor`).
                  Имя, которое и вызывается, и имеет члены (`decimal(x)` и `decimal.max`,
                  `Number`, `String`, `Boolean`, `Array<T>(n)`), описано сигнатурой вызова
                  в своём интерфейсе: `(value: string): Result<double, NumberError>;` —
                  это поле без имени с ObjectTypeField.call; разрешено только библиотеке,
                  в коде программы это по-прежнему TZ1327, а `new (…): T` — TZ1327 везде.
                  То, по чему идёт `for...of`, имеет член `[Symbol.iterator]()` (массив,
                  строка, `Map`, `Set`, `TypedArray<E, Self>`, `Intl.Segments`, итератор),
                  а то, по чему идёт `for await`, — `[Symbol.asyncIterator]()`
                  (`AsyncGenerator`, `Interface` из readline): тип элемента перебора
                  берётся из объявления, как у класса программы.
                  Объявленная без тела функция может иметь несколько подписей с одним
                  именем. Все модули, которые компилятор держит внутри себя, описаны так
                  (15: `node:fs`, `node:fs/promises`, `tz:fs`, `node:readline` с `promises`,
                  `node:child_process`, `node:crypto`, `tz:crypto`, `tz:string` и описанные
                  раньше). В fs.d.tz, fs_promises.d.tz и child_process.d.tz у функции своя
                  подпись на каждое сочетание настроек, от которых зависит тип (`encoding`, `shell`,
                  `stdio`, `flag`). Типы ошибок — не глобальные имена: файлы ошибок
                  (fs_errors.d.tz, crypto_errors.d.tz, child_errors.d.tz) — модули только
                  для библиотеки (`tz:fs/errors`…), модуль node импортирует из такого
                  нужные типы и отдаёт их списком `export { … }`; в файле объявлений
                  библиотеки `type` и `interface` читаются и без `export`. Реэкспорт
                  `export { a } from "x"` в модуле-объявлении ленивый: модуль `x`
                  загружается, только когда кто-то просит одно из этих имён (Loader:
                  askedRequests дописывает такие запросы в список того же цикла visit) —
                  так `node:fs` отдаёт `createReadStream` и классы потоков, а
                  `node:process` — `stdin` / `stdout` / `stderr`, не загружая библиотеку
                  потоков в каждую программу. После обхода: PartialClasses.join, затем
                  встроенные объявления (prelude.d.tz, iterate.tz) — в Program.builtins;
                  модули, до которых дошли только глобальные файлы, вместе с ними лежат в
                  Program.ambient — в выводе команд их нет;
                  load/library-mentions/ — LibraryMentions.imports(токены, дерево): неявные
                  импорты файла программы — глобальные имена библиотеки (`URL`, `fetch`,
                  `Headers`…), которые в тексте есть не после точки и которых файл сам не
                  объявляет и не импортирует, плюс `Intl.Locale` и потоки `process`; они
                  лежат в Module.implicit, дерево файла не меняется; загрузчик для этого
                  лексит файл сам и отдаёт токены парсеру (Parser.parseLexed);
                  load/partial-classes/ — PartialClasses: склейка частей `partial class`.
                  Часть импортирует свой класс, а файл класса перечисляет файл части
                  строкой `import "./часть.tz"`; методы части дописываются в methods
                  класса, сами узлы частей уходят из items в Module.parts (по ним видно, в
                  каком файле написан метод); ошибки 22xx: часть без импорта класса, класс
                  из библиотеки, файл не перечислен, поле, конструктор, extends или
                  декоратор в части, другие параметры типа, метод с тем же именем в другом
                  файле;
                  load/module-resolver/ — ModuleResolver.resolve(папка, путь из импорта) →
                  Resolution: File, Library, Package или Problem (код и детали ошибки). На
                  диск ходит только он: относительный путь `./x` — кандидаты `x.tz` и
                  `x/index.tz`, путь с `.tz` или `.json` — как написан, `./x/` —
                  `x/index.tz`; имя сверяется со списком папки (readdirSync, список папки
                  читается один раз), поэтому другой регистр букв — ошибка TZ2006 на любой
                  системе; модуль библиотеки, и написанный на tz, и описанный файлом
                  объявлений (`node:fs`, `tz:io`…), — вид Library с его записью; встроенный
                  модуль, которого нет или который ещё не сделан, — ошибка 2009–2016; пакеты (имя без
                  `./`) пока не ищутся, файл `.json` не читается — у импорта вид Package,
                  Json;
                  program/module/ — программа как данные (types/module.types.tz):
                  SourceText, ParsedFile, ParsedDeclaration, Module { id, name — путь от
                  папки главного файла через `/`, source, file, errors, declaration, links },
                  ModuleLink { kind: LinkKind, from, target — id модуля }, Program { modules
                  — по id, order — по порядку загрузки }; расширения файлов и разделители
                  пути — в const/module.const.tz;
                  semantic/ делится на те же группы, что compiler/semantic (declaration,
                  types, code, flow, generics, inference, library); папка группы появляется
                  с первым классом, сейчас есть только declaration — имена и модули;
                  semantic/declaration/module-binder/ — ModuleBinder: имена между модулями
                  (new ModuleBinder(program).run() → ModuleNames[] в порядке order). Три
                  прохода по модулям: declareNames — имена верхнего уровня (переменные,
                  функции, классы, типы, enum; часть `partial class` имени не объявляет),
                  exportsOf — экспорты, bindImports — импорты. exportsOf — «дверь»: экспорты
                  модуля считаются по требованию обычной рекурсией, как Loader.visit —
                  состояние New / Exporting / Exported у BoundModule, готовое возвращается
                  сразу, а модуль, который сам сейчас считается (круг `export *`), отдаёт
                  то, что уже набрал; сначала именованные экспорты, потом `export *`; части
                  — в parts/: DeclaredBinder, ExportBinder, ImportBinder, ModuleLookup
                  (модуль, экспорт и импорт по номеру), BinderErrors; ошибки — в списке своего модуля, по порядку текста;
                  semantic/declaration/name-resolver/ — NameResolver: имена внутри кода
                  (new NameResolver(program, names).run() → ModuleScopes[]): собирает
                  глобальные имена из встроенных объявлений (Program.builtins) и для каждого
                  модуля запускает ScopeTraversal;
                  semantic/declaration/scope-traversal/ — ScopeTraversal: один обход дерева модуля со
                  стеком областей; части — в parts/:
                  DeclarationTraversal (объявить импорты, инструкции блока, параметры типа),
                  StatementTraversal, ExpressionTraversal, TypeTraversal, ClassTraversal
                  (классы и функции), UseTraversal (использование имени), JumpTraversal,
                  ImportTraversal, MissingTraversal, ScopeErrors, MarkTraversal (пометка
                  `Read` / `Own` … там, где она ничего не значит, — TZ4074–TZ4078; саму пометку
                  читает AstTree, часть MarkReader, для всех слоёв одна). Блок сначала
                  объявляет все свои имена, потом обходится, поэтому функция видна до своей
                  строки; у значений и у типов свои пространства (class и enum — в обоих);
                  параметры и тело функции — одна область; тело цикла, ветка if, весь
                  switch — свои; переменная читается только после своего объявления, если
                  чтение в той же функции (TZ2307); статический метод не видит параметров
                  типа класса; метод части класса обходится в модуле части; имя ищется в
                  областях, потом среди встроенных объявлений и таблицы глобальных имён;
                  ненайденное имя — часть missing: имя из kAbsentNames — своя ошибка с
                  объяснением (`Error` и его виды — TZ2311, `eval` и `Function` — TZ2312,
                  `Proxy` — TZ2313, `require` — TZ2314, `long` — TZ2315, тип `bigint` —
                  TZ2316, `BigInt` и два его массива — TZ2317, `SharedArrayBuffer` —
                  TZ2318, `WeakMap` / `WeakSet` — TZ2319 с именем замены), имя, которое
                  есть только как тип (`Ok`, интерфейс, параметр типа), — TZ2310 «is a
                  type, not a value», остальное — TZ2301 / TZ2302 / TZ2308;
                  шаг типов (начат 19 ноября; первый срез — написанные типы, без выражений):
                  program/type/ — тип как данные (types/type.types.tz): TypeKind и запись
                  своего вида на каждый (IntType, ArrayType, UnionType, ResultType,
                  DictType…; у целого — число бит, знак и wraps: `Bit.Wrap32` и
                  `Bit.Wrap64` — целые, которые считают по кругу); основа — виды C++
                  (compiler/program/types), но встроенные
                  классы — не особые виды, а объявления; `Result`, `Promise`, итератор и
                  `Record` / `Map` / `Set` — свои виды; `T | undefined` — обычное
                  объединение; program/type/type-store/ — TypeStore: единственное место,
                  где создаётся тип; на одинаковый запрос отдаёт тот же объект, поэтому
                  типы сравнивают `==` и кладут ключом в Map; рядом с типами хранилище
                  держит то, что про тип узнаётся позже: родителей экземпляра класса
                  (inherit / parentsOf — базовый класс и интерфейсы из `implements`) и
                  ограничение параметра типа (constrain / constraintOf); объединение хранилище само
                  раскладывает (вложенные — в плоское, повторы и `never` убирает,
                  `undefined` — в конец, `unknown` поглощает всё), порядок полей объекта
                  на тип не влияет; program/type/type-text/ — TypeText: тип текстом, как
                  его пишет C++ в ошибках: у типа с именем (store.label — имя, которое
                  встретилось первым) печатается имя, structure() — сам тип без имени;
                  semantic/types/type-resolver/ — TypeResolver, один на программу: запись
                  типа из дерева (TypeRef) → тип, обычной рекурсией, в контексте
                  TypeContext { module, bindings — параметр типа → его аргумент, place —
                  где стоит тип: обычное место, образец после `extends`, список остаточного
                  параметра }; одна ошибка на место и код (ModuleRecord.reported): тело
                  обобщённого псевдонима разбирается на каждый набор аргументов; части —
                  type-system/parts/resolver/<часть>-resolver.tz: builtin (имена встроенных
                  видов по таблицам const/type-resolver.const.tables.tz: kPlainTypes,
                  kGenericTypes с числом аргументов и примером для ошибки), forms (кортеж,
                  объект, функция, литерал), declared (имя, объявленное в программе:
                  параметр типа, импорт — по цели, которую нашёл связыватель, класс → вид
                  Instance с аргументами, число аргументов и значения по умолчанию; с
                  экземпляром сразу разбираются его родители — в месте TypePlace.Base, где
                  базу можно написать без аргументов: `extends EventEmitter`),
                  constraints (ограничения параметров типа: параметр без привязки
                  создаётся через opened() вместе со своим ограничением — его запись несёт
                  символ имени, NameSymbol.constraint; аргумент обобщённого псевдонима и
                  класса сверяется с ограничением там, где написан, — TZ2434; ограничение,
                  записанное объединением, — это варианты: аргумент должен подойти одному
                  целиком; подходит то, что превращается в ограничение
                  (TypeRelation.converts), для объекта — ещё и всё, у чего есть его члены:
                  объект с лишними полями, экземпляр класса с такими открытыми полями и
                  методами, свои или унаследованные (часть methods); `unknown[]` — любой
                  массив или кортеж; параметр типа подходит своим ограничением; операция,
                  которая ещё не посчитана, и место `infer` ждут аргументов;
                  typeParameters() — правила самого списка параметров: имя встроенного
                  типа — TZ2437, значение по умолчанию не подходит ограничению — TZ2435,
                  параметр без значения по умолчанию после параметра с ним — TZ2436),
                  aliases (дверь псевдонима с состояниями AliasDoor: ключ — модуль, место и
                  аргументы, так что `Box<int>` — это тело, разобранное заново с T = int;
                  повторный вход в дверь в работе — круг: псевдониму объекта и объединения
                  заранее выдаётся пустой тип (store.reserveObject / reserveUnion), на него
                  и ссылается тело, а после разбора он заполняется — так `Tree` и `Twin`
                  с одинаковыми полями остаются разными типами, как в C++; остальным —
                  TZ2403, объединению с собой или с `undefined` — TZ2404; интерфейс — тот
                  же псевдоним объекта, поля баз складываются), enums (числовой enum — `int`,
                  текстовый — объединение литералов с именем, член — литерал его значения),
                  modules (запись модуля ModuleRecord: использования имён-типов по месту,
                  объявления типов верхнего уровня, объявленные классы `.d.tz`; встроенный
                  файл без модуля — iterate.tz — получает отрицательный номер; индекс
                  глобальных имён: имя → модуль, слово пространства имён → модуль),
                  intersections (`A & B`: объекты складываются — каждый член объединения
                  слева с каждым членом справа; поле, написанное с обеих сторон, — одно:
                  тип тот же или литерал и его тип, иначе TZ2433; необязательное — только
                  когда оба такие, `readonly` — когда хоть одно),
                  globals (глобальное имя: сначала таблицы встроенных видов, потом индекс,
                  потом kLibraryGlobals; `Intl.NumberFormat` — в модуле пространства или в
                  модуле члена из kLibraryMembers; объявленный класс → Instance; в файлах
                  самой библиотеки имя встроенного вида — это вид, даже когда рядом лежит
                  его объявление: `Generator` в iterator.d.tz); имя типа из пространства
                  печатается со словом: `Intl.NumberFormat`, `Bit.Wrap32`), operations
                  (`keyof T`, `T[K]`, `A & B`), members (открытые поля класса для `keyof` и
                  `T[K]`), mapped (`{ [K in Keys as Name]?: V }`: значение разбирается
                  заново для каждого ключа с K = литерал; `readonly` берётся у поля
                  источника при `keyof T`, `?` — только когда значение ровно `T[K]`),
                  templates (текст из частей: объединения литералов перемножаются, иначе
                  вид Template; `Capitalize` и три другие операции над текстом),
                  conditionals (`C extends E ? A : B`: вопрос о параметре задаётся каждой
                  части объединения отдельно; отношение — semantic/types/type-relation/
                  TypeRelation.extends; разбирается только выбранная ветка; `infer X` в
                  образце — место, которое заполняет сравнение: TypeRelation.matches
                  отдаёт, что на каком месте оказалось, и ветка «да» разбирается с этими
                  привязками). TypeRelation.converts (части conversion и references) —
                  «значение одного типа годится туда, где ждут другой», как
                  isImplicitlyConvertible у C++: литерал — в свой тип, член — в
                  объединение, объединение одного представления — когда годится каждый
                  член (isTagged: члены разных представлений — нет), класс — в базовый
                  класс и в интерфейс из `implements`, объект — в объект с теми же полями
                  и в `Record<string, V>`, массив — в массив, когда элементы — та же
                  ссылка (sameReference: `Child[]` в `Base[]`), `Result` — по половинам,
                  в `Json` — то, что Json хранит, в `object` — объекты, в `unknown` — всё,
                  кроме `void`; расширение обобщённого класса по его параметрам (ковариантность)
                  пока не разбирается. TypeRelation (type-system/parts/relation/pattern-relation):
                  образцы массива, кортежа с `...` в любом месте, функции (`...args: infer
                  A` берёт параметры кортежем, необязательные — с `?`), обобщённых типов,
                  объекта, текста (`${infer H}-${infer R}`, `infer N extends int` — число из
                  текста). Кортеж в типе может разворачивать другой (`[...Acc, H]`).
                  Операция, у которой операнд ещё параметр типа, остаётся видом Operation
                  и печатается как написана (`keyof T`, `T extends string ? int :
                  boolean`); псевдоним, который зовёт себя с ещё не известными
                  аргументами, остаётся ссылкой, а с известными — считается дальше, не
                  глубже 1000 раз (TZ2409). Правила написанного типа — части rules,
                  unions, signatures и проверки в forms; тексты — как у C++. rules: место
                  значения (value(): переменная, параметр, поле, элемент кортежа, значение
                  отображённого типа, аргументы `Map` / `Set` / `Record` и первый аргумент
                  итератора — число таких аргументов в kGenericTypes.values; ограничение
                  параметра типа) не принимает
                  `void` (TZ2411; параметр типа, которому дали `void`, принимает) и
                  `undefined` в одиночку (TZ2410; тип результата и `Promise<T>` — только
                  второе; псевдоним, аргумент обобщённого типа и половины `Result` — что
                  угодно); массив из `void` / `undefined` — TZ2415; ключи `Record` — только
                  текст: `string`, литералы, текстовый enum, шаблон (число — TZ2416 с
                  объяснением, остальное, и параметр типа тоже, — TZ2417), а `Record` с
                  ключами-литералами — это объект с такими полями (`Record<"a" | "b",
                  int>` — `{ a: int; b: int }`, значение с `undefined` — поле с `?`);
                  `null` — TZ2413;
                  `infer` вне образца — TZ2432. unions: `void` в объединении — TZ2412;
                  `null` — только рядом с Json, и тогда пропадает (`Json | null` — это
                  Json), иначе TZ2414; объединение проверяется целым, после раскладки: два
                  массива (TZ2420), две функции (TZ2421), два итератора одного рода
                  (TZ2422), два Promise (TZ2423), два объекта модуля с пометкой `untagged`
                  в таблице библиотеки — Intl и node:crypto (TZ2424), Json с тем, что Json
                  и сам хранит, — по таблице kJsonKinds (TZ2425), Result (TZ2426).
                  signatures: signature() строит тип функции из мест параметров
                  (ParameterSite: имя, место, вид ParamKind, тип) — одна дорога для типа
                  функции и для объявления; обязательный параметр после `?` — TZ2427
                  (значение по умолчанию правило не включает и не нарушает), остаточный
                  параметр — массив, кортеж или параметр типа с таким ограничением
                  (TZ2428). forms: кортеж с
                  `...T[]` — только в списке остаточного параметра и в образце (TZ2418), и
                  после него ничего не стоит (TZ2419); поле дважды — TZ2429; несколько
                  сигнатур метода — только в теле интерфейса или псевдонима (TZ2431), и
                  разных (TZ2430). Послабления библиотеки: `undefined` в одиночку и `null` —
                  в любом её файле; объединения, которые не различить, — в модуле из одного
                  файла объявлений (за ним код на C, а не на tz). Операция над типом-ошибкой
                  второй ошибки не даёт. Типы объявлены только на
                  верхнем уровне модуля; `typeof` в типе — следующий шаг, пока даёт
                  тип-ошибку («?» в выводе);
                  semantic/declaration/declaration-types/ — DeclarationTypes:
                  типы объявлений верхнего уровня модуля (переменная, функция,
                  псевдоним, интерфейс, enum) и, под функцией, её локальных переменных
                  и вложенных функций → program/module-types/ ModuleTypes { module,
                  declarations }; сначала ExpressionTypes.checkModule() обходит код
                  модуля, тип переменной даёт ExpressionTypes.variable(), функции —
                  functionOf(); ошибки шага — у TypeResolver и у ExpressionTypes по
                  модулю (problems);
                  шаг выражений (начат 19 ноября; срезы: скаляры и переменные верхнего
                  уровня, литералы массивов и объектов, арифметика, сравнения, логика,
                  свёртка констант, имена и тела функций, вызовы и члены, библиотека,
                  замыкания, тела классов, обобщённые вызовы, правила классов, индексы,
                  доказательства границ, await):
                  semantic/code/expression-types/ —
                  ExpressionTypes, один на программу: typed(expr, wanted) — тип выражения
                  там, где ждут wanted (без wanted — сам по себе), coerce() — сверка уже
                  найденного типа с wanted (TypeRelation.converts) и ошибка, checked() —
                  оба шага; place — хвост ошибки «of field 'id'», «of element 1», «of key
                  'a'» ({place} в текстах TZ2501–TZ2519). Части: literals (литерал и константа,
                  которая им задана, — LiteralValue: вид, текст, целое и знак; без
                  ожидания литерал расширяется: `1` — `int`, `1.5` — `double`; место с
                  литералами в типе получает точный тип, место с числовым типом — этот
                  тип: `const d: double = 1`; целое сверяется с границами типа по таблице
                  kIntLimits — TZ2506), variables (дверь переменной верхнего уровня
                  VariableDoor: тип и, для `const` без написанного типа, её литерал; запись
                  модуля ValueRecord — использования имён-значений и объявления по месту;
                  `undefined` без типа — TZ2507 / TZ2508, ни типа, ни значения — TZ2509),
                  mismatch (ошибка «не подходит» с причиной: TZ2501 — без причины, TZ2502
                  — целое в другой числовой тип, с именем преобразования, TZ2503 — double
                  в целое, TZ2504 — double в decimal, TZ2510 / TZ2511 — decimal в число и в
                  Json, TZ2512 — словарь 64-битных целых в Json, TZ2505 — литерал вне
                  значений объединения, с перечнем «which holds 1 to 2», TZ2635 — `int`
                  там же, с советом проверить; `int`-константа внутри перечня подходит,
                  целое дерево литералов подстраивается под числовой тип; пара из двух
                  ссылок — объект, массив, класс — сверяется, только если значение —
                  литерал или причина не зависит от расширения при чтении: объект в класс
                  TZ2513, кортеж в массив TZ2516, `readonly`-массив в обычный TZ2017
                  (и внутри другого типа; `Read<T[]>` принимает оба вида), объект с
                  `readonly`-полем в объект с обычным TZ2018 (так же; класс с таким полем
                  не `implements` интерфейс с обычным — TZ2019, и не наследник
                  класса с обычным — TZ2020; обратно, наследник не открывает
                  `readonly`-поле — TZ2021), `readonly`-кортеж в обычный TZ2023, Json во что-то
                  TZ2517, не-объект в
                  `object` TZ2518, массив или объект в Json TZ2519; литерал-объект в
                  объединение — TZ2514 / TZ2515), arrays (литерал массива как в C++: Json
                  ждёт `Json[]`, из объединения берётся член-массив, кортеж — по местам,
                  TZ2525 / TZ2526; без типа элемента два прохода: сначала всё, кроме чисел,
                  потом числа с подсказкой — тип числа среди остальных или `double`, если
                  есть дробное; дальше типы сводятся unionUnify, ошибки TZ2521–TZ2524;
                  `...` массива, строки и кортежа — TZ2527–TZ2530, итераторы, Map, Set и
                  экземпляры пока дают тип-ошибку молча), objects (ключи: `a = 1` — TZ2531,
                  ключ в скобках — строка-литерал или константа, иначе TZ2532–TZ2534,
                  поле дважды — TZ2535; объединение — член по именам полей и
                  значениям-литералам; поля по типу — TZ2536 / TZ2537 / TZ2538, без типа —
                  тип из значений, `undefined` — TZ2539; `...`, методы и ключ-объединение
                  пока дают тип-ошибку молча), dictionaries (Record — TZ2540–TZ2542, Json —
                  TZ2543–TZ2546), unify (сведение двух типов: unify — как C++ «WHOLE»,
                  unionUnify — с объединением, если правило объединений его пускает;
                  правило — TypeResolver.unionProblem), arithmetic (`+ - * / % **`, `& | ^`,
                  сдвиги, как в C++: подсказки литералам — тип ожидаемого числа или другой
                  стороны, «видимый» тип литерала — его основа, литерал-константа
                  подстраивается под другую сторону; разные числа — TZ2548 с примером из
                  текста программы, не числа — TZ2549 / TZ2550; деление на константу 0,
                  отрицательная степень, сдвиг за ширину — TZ2551–TZ2553; биты —
                  TZ2554–TZ2558), operands (текст операндов из BinaryExpr.source для
                  примеров), concatenation (`+` со строкой — строка; число или boolean со
                  строкой — TZ2568–TZ2570 с шаблоном из текста цепочки `a + b + c`, что не
                  становится текстом — TZ2571–TZ2579), decimals (TZ2564–TZ2567, TZ2580),
                  unary (`-`, `+`, `~` — TZ2559–TZ2563), constants (целая константа —
                  `decimal`: литерал, `-литерал`, `const` с константой —
                  VariableDoor.constant, свёрнутое выражение — память folded; константа,
                  заданная одними литералами без типа, — VariableDoor.isWhole: подстраивается
                  под место, как литерал), folding (свёртка как в C++: `+ - * / % **`, биты,
                  сдвиги, унарные `-`, `+`, `~` над константами; не влезло в тип —
                  TZ2633, в 64 бита — TZ2634, с числом, в которое завернулось бы; точный
                  счёт — `decimal`, текст большой степени — ближайший `double`),
                  comparisons (`==` и `!=`: целые любых типов сравниваются, остальное —
                  через unify и «сравнимость», `null` — только у Json, TZ2581, Result —
                  TZ2582; `<` и прочие — строки, числа одного типа, целые, `decimal`;
                  `??` — общий тип сторон; подсказка литералу — тип другой стороны),
                  typeof (`typeof x` — string; `typeof x == "имя"` — имена, которые даёт
                  тип, TZ2583–TZ2588), unary (ещё `void` — TZ2589 / TZ2590 и постфиксный
                  `!` — TZ2591–TZ2593), truth (можно ли проверить значение на истинность:
                  boolean, строка, `undefined`, объект или массив, который может быть
                  undefined, — да; число, Json, unknown, Result, объект, массив,
                  функция — ошибка TZ2594–TZ2629, текст по виду значения и по месту:
                  условие, `!`, `&&`, `||`; слово «a number» / «a decimal», «an object» / «a
                  Promise» подставляется в текст), logic (`!` — boolean; `&&` и `||` —
                  общий тип того, что даёт левая сторона, и правой, TZ2630 / TZ2631;
                  вложенные `&&` / `||` слева проверяются как в C++ «tested»; `?:` —
                  ветки с подсказками литералам, общий тип — TZ2632; текст значения
                  для советов — sourceText). Константа, заданная строкой или выбором строк
                  (`const e = fast ? "up" : "down"`), хранит тексты (VariableDoor.texts) и
                  там, где ждут литералы строк, читается как их объединение.
                  `null` там, где ждут Json, — Json, иначе TZ2547. Имена и тела
                  функций: index (запись модуля ValueRecord — все объявления по месту:
                  переменные любой глубины и переменные `for...of`, функции, параметры,
                  имена, которым что-то присваивают), names (имя — переменная любой
                  глубины, параметр, объявленная функция, импорт — объявление в другом
                  модуле; enum как значение — TZ2636), functions (дверь функции:
                  параметры — написанный тип, литерал по умолчанию или TZ2637 / TZ2638,
                  `?` даёт внутри `T | undefined`; результат написан или выведен из
                  `return`: общий тип, с undefined, если тело может кончиться без
                  `return`, TZ2643 / TZ2644; обобщённая функция как значение пока даёт
                  тип-ошибку; функция с лишними необязательными параметрами подходит,
                  как в C++), statements (обход тела: объявления, выражения, условия,
                  циклы, `switch` — непокрытые литералы TZ2645, `return` — TZ2639–TZ2642),
                  reachability (кончается ли тело `return` на каждом пути: как в C++,
                  с `process.exit` и `panic`), narrowing (сужение типа переменной и
                  параметра, которым ничего не присваивают: `!= undefined`, `==`
                  литерал, `typeof`, `instanceof`, истинность, `!`, `&&`, `||`, после
                  ветки, которая уходит, в теле цикла, в ветках `?:`). Вызовы и члены:
                  members (член: поле объекта, член enum — литерал или TZ2646, `length`
                  строки, массива и кортежа, нет такого — TZ2647 / TZ2648 / TZ2649,
                  значение может быть undefined — TZ2650; `?.` даёт `| undefined`, только
                  если звено и правда может быть undefined — счётчик shortCircuits),
                  variants (член объединения: общий базовый класс, поле всех членов —
                  объединение их типов, TZ2665–TZ2667 с подсказкой тега, `instanceof` или
                  `in`), instances (поле и метод экземпляра своего класса и его предков,
                  метод из части класса — с её файлом и параметрами типа; private /
                  protected — TZ2652 / TZ2653, static — TZ2654 / TZ2684; `new` своего класса:
                  конструктор свой или предка, TZ2663 / TZ2664, обобщённый — только с
                  написанными аргументами типа), calls (вызов объявленной функции, значения
                  функционального типа, поля, метода; `this`-параметр прямого вызова —
                  первый аргумент, у значения — TZ2661; не функция — TZ2657 / TZ2658 /
                  TZ2660 / TZ2662, может быть undefined — TZ2651 / TZ2659), arguments
                  (число аргументов TZ2655, `...` только в остаточный параметр TZ2656,
                  `...` кортежа фиксированной длины раскрывается, остаточные аргументы
                  сверяются как литерал массива), flow (ключ пути `a.b.c` для фактов;
                  присваивание сужает переменную до типа значения, `||=` / `??=` — до
                  определённого, перед циклом и после присваивания факты пути
                  забываются, после `if` факты веток сливаются), guards (`Array.isArray`,
                  `x is T`; про булеву функцию или метод своего класса, через которые
                  C++ сужает по их телу, self пока знает только, что тип аргумента
                  неизвестен). Сужение теперь и по члену (`s.kind == "a"` сужает `s`,
                  `?.` — звенья), по `case`, по инициализатору и присваиванию. Рекурсия:
                  вызов функции, тип которой ещё выводится, даёт тип-ошибку, и такой
                  `return` пропускается; есть рекурсия — тело обходится заново с
                  предположенным типом, до 8 раз, как в C++; одни такие `return` —
                  TZ2669 / TZ2670. Вызов функции, которая ничего не даёт, в переменной —
                  TZ2668, в условии — TZ2674, справа от `&&` / `||` — TZ2675; присваивание в
                  условии — TZ2676 / TZ2677; `length` в условии — TZ2678–TZ2683; экземпляр
                  класса в другой класс или в объект, которого класс не реализует, —
                  TZ2671 / TZ2672; значение, которое может быть undefined, — TZ2673.
                  Ошибка с тем же местом и кодом пишется один раз. Библиотека: names
                  (глобальное имя-значение — `declare const` и `declare function` глобальных
                  модулей; имя с несколькими объявлениями — перегрузка, молчит), library
                  (член и метод строки, числа, boolean, decimal, массива, Result,
                  итератора, Map / Set, Promise, класса библиотеки — по интерфейсу или
                  классу из файла объявлений: TypeResolver.libraryShape / libraryInstance;
                  обобщённый метод, перегрузка и методы, тип которых C++ доказывает или
                  уточняет (`at`, `pop`, `filter`, `split` по regex), молчат), construction
                  (`new` класса библиотеки: Map / Set / Promise — по аргументам типа или
                  по месту, остальные — экземпляр класса объявлений), statement-values
                  (вызов-оператор, Result которого не используют, — TZ2685, Promise без
                  `await` — TZ2686–TZ2688 с текстом оператора), destinations (литерал
                  объекта без типа берёт тип места, куда идёт дальше: аргумент своей
                  функции, переменная с типом, `return` функции с типом, — если подходит
                  без ошибок). Вызов библиотеки «мягкий»: аргументы не сверяются и не
                  обходятся, результат `unknown` — тип-ошибка, отсутствующий член
                  интерфейса библиотеки молчит (TypeResolver.isLibraryShape). Замыкания:
                  closures (стрелочная функция и функция-выражение: параметр без типа
                  берёт тип места, куда функция идёт, иначе TZ2689; написанный тип,
                  которого место не даёт, — TZ2691; результат места проверяется у
                  `return` и на каждом пути, место с `void` — результат `void` без
                  проверки; меньше параметров, чем у места, — тип места; в теле видны
                  факты только `const`); функция не того типа — TZ2690; аргумент-замыкание
                  вызова библиотеки обходится с параметрами из объявления, результат не
                  сверяется. Тела классов: classes (методы и конструкторы своего класса
                  обходятся с `this` — экземпляром класса, у обобщённого — тип-ошибка;
                  `this` вне метода — TZ2692; внутри класса его private / protected
                  доступны; метод без написанного результата выводится, как функция, —
                  через дверь функции с кодом части класса; статический член — через
                  имя класса, нет такого — TZ2693, `prototype` — TZ2694; метод, к которому
                  нет доступа, не вызывается дальше; abstract-метод не обходится;
                  параметр без типа у метода класса-наследника — тип-ошибка молча, тип
                  даёт метод предка). Обобщённые вызовы: generics (вызов обобщённой
                  функции, метода и `new` обобщённого класса, как в C++: число
                  аргументов, аргументы типа — TZ2695; иначе параметры типа выводятся из
                  аргументов — сильные кандидаты, слабые у литералов, отдельно целые
                  литералы, — потом из места, куда идёт вызов; кандидаты не сводятся —
                  TZ2697; замыкания и литералы, которым нужен контекст, — после этого с
                  уже известными типами, параметр замыкания без них — TZ2698 / TZ2699;
                  невыведенный — значение по умолчанию или TZ2696; ограничение — TZ2434;
                  потом аргументы сверяются с подставленными типами), candidates
                  (кандидаты из пары «тип параметра — тип аргумента»), bindings
                  (сведение кандидатов, ограничения, значения по умолчанию), shapes
                  (тип литерала без обхода, аргументы, которым нужен контекст),
                  generic-classes (обобщённый метод, `new` без аргументов типа);
                  подстановка — TypeResolver.substitute / substituteValue (void в месте
                  значения — undefined, как в C++). Вызов с аргументом неизвестного self
                  типа, с параметрами-списками (`A extends unknown[]`) и с операциями над
                  типами в параметрах молчит; обобщённый метод библиотеки выводится
                  «мягко» (без ошибок вызова), методы Result — тип-ошибка. Аргументы типа
                  у необобщённой функции — TZ2700, у метода — TZ2701. Литерал массива без
                  типа тоже берёт тип места. Аргументы «мягких» вызовов библиотеки, части
                  шаблонов, `await`, `in`, индекс набираются (walks; выражения, которым
                  нужен контекст, пропускаются). Классы: class-rules (`instanceof`,
                  присваивание методу, полю `readonly`, статическому члену, `this` в
                  статическом методе и в `function`, `super.x`), class-fields (повтор
                  члена, значения полей, статические поля), class-heritage (`super(...)`
                  в конструкторе наследника, `override`, результат метода от предка или
                  интерфейса), class-contracts (`implements`, abstract-методы,
                  `super.m()`); тела обобщённых функций — `T` без ограничения
                  (оператор, член, условие). indexes (кортеж, объект, Record, Map / Set,
                  `in` и `delete` у объекта, методы кортежа, `toString` в шаблоне), bounds
                  (индекс массива и строки: элемент, если доказано, что индекс внутри,
                  иначе `T | undefined`; доказательство — неравенства «верх − низ ≥ k» в
                  карте фактов из сравнений, объявлений, присваиваний, длин литералов и
                  циклов), awaits и promises (`await`, Promise без отказа),
                  class-init (поля в конструкторе: какие поставлены — факты `#set|имя`,
                  какие ещё пусты — `#empty|имя`, второе заполнение `readonly` TZ2024,
                  чтение и `this` до всех полей, пустые значения полей класса без
                  конструктора), class-redeclare (поля и методы наследника против предка,
                  цикл `extends`, конструктор, который зовёт переопределённый метод),
                  callbacks (колбэки методов массива, встроенные функции значением),
                  use-order (порядок объявлений, функция в `switch`, `call`/`bind`,
                  `join`/`sort` без функции), object-fit и object-rules (точные объекты
                  не из литерала, запись полей, `??=`, `for…of`, свой инициализатор,
                  забывание фактов о полях после записи и вызова), generators (вывод
                  `Generator<Y, R>`, значение `yield`), dict-rules (Map и Set: свойства
                  вместо записей, `delete`, `in`, `for…in`, `Object.keys`), enum-uses
                  (член enum, индекс enum, сравнение с enum), predicates и
                  guard-summaries (`x is T` и сводки булевых функций: факты «да» и «нет»,
                  с фактами границ, переносятся с параметров на аргументы), unknown-uses
                  (член, вызов, индекс у `unknown`), casts (`as`), result-uses (Result,
                  которого не проверили), legacy-calls (`escape`, `isNaN` и другие
                  старые имена JS), generic-values и generic-rules (обобщённая функция
                  значением, правила тел обобщённых классов), overloads (перегрузки
                  методов и конструкторов: ранги вариантов, как в C++), dict-sources
                  (`new Map` / `new Set` из источника, `...` в литерале объекта и Record),
                  iterables (`Iterable<T>`, `for…of` по классу), async-calls (колбэк
                  `forEach` с Promise, `new Promise` с `reject`, аргументы таймеров,
                  `process.on` для исключений), number-calls (`d.toInt()` без округления,
                  `Math.min/max/clamp` с разными типами), dates и date-fields (`new
                  Date`, `Date()`, `Date.UTC` / `Date.parse`, методы даты, поля и сеттеры
                  с проверкой месяца, дня в месяце и времени, текст даты в коде, `+`, `-`
                  и сравнения с датой; текст даты разбирает semantic/library/date-reader/
                  DateReader — порт runtime/library/date/date_parse.c: read() → поля даты,
                  времени и зоны или undefined, если JavaScript текст не прочтёт);
                  `instanceof Date / Map / Set` — в class-rules), key-loops (`for…in`:
                  индексы массива и строки, не объект, Map / Set), patterns (временные `%n`
                  деструктуризации: источник шаблона массива и объекта, элемент `%n[i]`;
                  имена `%n` ищутся по имени — ValueRecord.hidden, их места совпадают с
                  местами имён шаблона), object-spreads (тип литерала объекта со `...`),
                  result-makers (`ok` / `err`: половина из места или из аргументов типа),
                  result-methods (сужение `isOk` / `isErr`, `value` / `error`, методы
                  Result), result-statics (`Result.combine…`, поиск Results в массиве);
                  переменная с `ok` / `err` берёт тип и из позднейших присваиваний
                  (DestinationKind.Assigned); json-uses (методы и ключи Json, проверки
                  аргументов `JSON.parse` / `JSON.stringify`), decimal-calls (`decimal(x)`,
                  `decimal.max/min/sum`, методы decimal по таблице, режимы округления;
                  текст числа проверяет semantic/library/decimal-text/ DecimalText — порт
                  runtime/library/decimal/decimal_text/decimal_text.h), js-forms (`in` и
                  `delete` у массива, строки и кортежа, `raw`, `String.raw`, число
                  аргументов помеченного шаблона), signatures (несколько сигнатур метода
                  интерфейса: выбор при вызове, значение без типа места, класс, который
                  реализует интерфейс, — по варианту на каждую), union-methods (вызов
                  метода у объединения объектов: у каждого члена есть метод одного типа;
                  тип, который реализует класс, TypeStore
                  отмечает как базу — markBase / isBase), class-values (классы как
                  значения: TypeKind.Class — `typeof User` и `Constructor<T>`, `new` от
                  значения, члены класса-значения, выражения класса и их `extends`,
                  `ConstructorArgs`; типы `typeof X` и `Constructor<T>` строит
                  TypeResolver в партиале class-values; захват переменных функции в
                  выражении класса проверяет ScopeTraversal).
                  Псевдонимы типов всех модулей разбираются до кода
                  (DeclarationTypes.resolveAliases), чтобы имя типа в тексте ошибки было
                  тем же, что у C++. Присваивание
                  сверяет значение с типом цели. Тела функций библиотеки пока не
                  обходятся. Выражение, которое срезы ещё не разбирают (приведение), даёт
                  тип-ошибку молча, и переменная с таким значением в выводе не
                  показывается.
                  С 22.11 ExpressionTypes режется: то, что не разбирает выражений и не
                  пишет ошибок, уходит в обычные классы вопросов по группам — класс
                  отвечает находкой (код и детали), пишет её тот, кто спросил; сам обход
                  остаётся одним классом из частей (раздел «Большой класс из частей»), части разложены по
                  группам и темам: semantic/<группа>/expression-types/parts/[<тема>/]<часть>-types.tz.
                  Сам класс, его types/ и const/ — в semantic/code/expression-types/. Темы
                  есть там, где частей много: code — calls, classes, dictionaries,
                  functions, indexing, members, objects, operators, statements; library —
                  date, decimal, result и пять частей без темы; flow, generics, inference,
                  types — без тем. Имена тем — как у подпапок compiler/semantic. Уже
                  вынесено:
                  semantic/types/type-questions/ — TypeQuestions: вопросы об одном типе
                  (isOptional, definedType, apparent, unionMembers, isObjectKind…), поле
                  types у обхода и у классов правил;
                  semantic/types/type-unifier/ — TypeUnifier: общий тип двух типов (unify,
                  unionUnify — с запасным объединением, commonType — более широкий из двух),
                  поле unifier;
                  semantic/types/literal-ranges/ — LiteralRanges: отрезки целых литералов
                  объединения (rangeIntervals, rangeText «1 to 5 or 9»), поле ranges;
                  semantic/types/mismatch-rules/ — MismatchRules: чем ответить, когда
                  значение не подходит месту: answerOf(given, wanted, texts) — код и детали
                  или ничего; обход собирает тексты выражения (имя, свежесть литерала) и
                  пишет ошибку; поле mismatches;
                  semantic/declaration/module-questions/ — ModuleQuestions: вопросы о модулях
                  программы (isLibraryModule), поле modules;
                  semantic/types/type-of-rules/ — TypeOfRules: имена typeof для типа и ответ на
                  сравнение с именем (answerOf), поле typeOfs; semantic/types/type-parts/ —
                  TypeParts: вопросы о частях типа (параметры внутри, unknown внутри), поле parts;
                  semantic/code/source-texts/ — SourceTexts: тексты для сообщений из исходника и
                  из дерева (operandTexts, sourceText, hintText, statementText), поле sources;
                  semantic/code/expression-shapes/ — ExpressionShapes: вопросы о виде выражения
                  без типов (isNumberTree, isFresh, isNeedingContext), поле shapes;
                  semantic/code/integer-math/ — IntegerMath: целая арифметика констант (wrapTo,
                  isInside, exactPower), поле integers; semantic/code/concatenation-rules/ —
                  ConcatenationRules: что нельзя склеить в текст (textAnswer, mixedAnswer), поле
                  concatenations.
                  Ответ класса правил — Finding { code, details } (diagnostic/types) или
                  SourceError, когда место ошибки выбирает правило.
                  Остальные классы собраны механически: методы части, которые трогают только
                  хранилище типов и другие классы правил, перенесены как есть, а те, что зовёт
                  обход, стали public. По группам: code — array-rules, overload-rules,
                  operator-rules, comparison-rules, logic-rules, callback-rules, call-rules,
                  dictionary-rules, function-rules, literal-rules, index-rules, object-rules,
                  decorator-rules, class-rules, statement-rules; flow — narrowing-rules,
                  bound-rules, flow-rules; generics — generic-rules; library — date-rules,
                  decimal-rules, result-rules, library-rules. Поле обхода называется по теме
                  (arrays, overloads, …, library). Все классы правил создаёт конструктор
                  ExpressionTypes;
                  Методы, которые только писали ошибку, стали правилами с ответом: одна находка
                  или ничего (SourceError | undefined; обход зовёт reportFound), список находок
                  (SourceError[]; reportAll), значение вместе с находкой (Checked<T> из
                  diagnostic/types: value и error; в обходе остался короткий метод, который
                  пишет находку и отдаёт значение). Имена: reportX → xError, xCheck остаётся;
                  Ошибки обхода и TypeResolver хранит diagnostic/error-log/ — ErrorLog (у каждого
                  свой): write() пишет ошибку модуля один раз на «место + код», of(module) — список.
                  Глушения нет. Проба (типизация, ошибки которой не нужны) — beginTrial() /
                  endTrial(): конец пробы убирает ошибки, записанные с её начала, и говорит, была
                  ли проба чистой. Объявление, которое проба открыла по пути (тело функции,
                  значение переменной, перечисление), оставляет свои ошибки: mark() перед работой,
                  keepSince() после — его второй раз не обходят;
                  Проверки, добавленные 23.11 (каждая — класс правил и место в обходе, где его
                  спрашивают): semantic/code/assignment-rules/ — AssignmentRules: составные
                  присваивания (`+=` к строке, биты у double, `|= 0`, `>>>=` у знакового, смешение
                  целых типов); semantic/inference/destination-rules/ — DestinationRules: какой тип
                  ждёт аргумент вызова метода (push, set, add…), чтобы литерал взял его;
                  semantic/flow/proof-rules/ — ProofRules: «докажи, что число в диапазоне»
                  (betweenError), части обхода flow/…/proof-types (requireBetween) и
                  range-types (valueRange — отрезок значений выражения);
                  semantic/flow/interval-math/ — IntervalMath: арифметика отрезков;
                  semantic/library/bytes-rules/ — BytesRules: элемент типизированного массива и
                  ошибка записи по недоказанному индексу; semantic/declaration/library-exports/ —
                  LibraryExports: что ответить на импорт имени, которого в модуле библиотеки нет
                  (таблица — program/library/library-exports/, собрана из таблиц C++);
                  load/embedded-files/ — EmbeddedFiles: размер файла для embedBytes.
                  Команда types идёт дальше после ошибок загрузки из списка
                  cli/types/types-command/const/…recoverable (присваивание шаблону как значение,
                  поле без типа), как это делает C++;
                  Добавлено 23.11 позже: semantic/library/byte-number-rules/ — ByteNumberRules:
                  числовые методы Buffer и DataView (вид числа по имени метода, место значения,
                  смещения и числа байтов, ошибки «не влезает»), часть обхода
                  library/…/parts/bytes/byte-number-types; flow/…/proof-types — requireUpTo
                  (смещение от 0 до длины минус размер); library/…/library-variant-types —
                  выбор варианта у перегруженных членов библиотеки; генерик-требования — часть
                  generics/…/requirement-types; тип части выражения без ожидаемого типа
                  спрашивают только через peekType (code/…/parts/expressions/expression-typing, рядом с
                  typed), чтобы потом его заменила таблица ответов. Файлы длиннее 700 строк
                  поделены: ClassRules → ClassRules (поиск членов и доступ), ClassValueRules
                  (`instanceof`, классы как значения, коллекции), ClassOverrideRules
                  (переопределения, контракты, абстрактные методы); ObjectRules → ObjectRules и
                  ObjectMemberRules (члены значений, методы объектов, ошибки полей);
                  GenericRules → GenericRules и GenericCallRules (ошибки обобщённых вызовов);
                  DateReader → DateReader, DateScanner (лексемы строки даты), DateValues
                  (диапазоны частей даты); новые части обхода: calls/…member-calls,
                  returns/…returns, branches/…switches, assignments/…assignment-checks,
                  flow/…changes, library/…declared-members, library/…library-statics;
                  ещё позже 23.11: library/byte-source-rules/ — ByteSourceRules (источники
                  байтов, кодировки), text-coder-rules/ — TextCoderRules, intl-rules/ —
                  IntlRules, fs-rules/ — FsRules, process-rules/ — ProcessRules, child-rules/ —
                  ChildRules, weak-ref-rules/ — WeakRefRules (TypeResolver держит свой экземпляр
                  для `WeakRef<T>` в аннотации), regex-parser/ — RegexParser (группы шаблона,
                  имена, обязательность; без синтаксических ошибок), regex-rules/ — RegexRules
                  (флаги, методы regex и строк с шаблоном), crypto-rules/ — CryptoRules (имена
                  хэшей и шифров, длины, опции, обратные вызовы, классы node:crypto; таблицы
                  const/…names сняты скриптом из C++) (SubtleRules — Web Crypto — убран
                  24.11 вместе с Web Crypto в языке);
                  части обхода library/…/parts/ (к имени прибавлено -types): bytes/byte-source,
                  byte-encoding, text-coder, intl/intl, date-option, fs/fs-call,
                  process/process, child/child-call, regex/regex, string-pattern,
                  crypto/crypto-call, crypto-form;
                  ещё: library/foreign-rules/ — ForeignRules (функции C: виды параметров и
                  результата, handle), части library/…/parts/: crypto/crypto-number,
                  fs/readline, timers/timer-promise, ffi/foreign, promise-list,
                  embed, reflect-call, console-call; code/…/parts/statements/for-await,
                  code/…/parts/expressions/report (problems, variable, report*);
                  declaration/scope-traversal/parts/import-traversal — импорт по умолчанию и
                  `import * as` встроенных модулей, 'neverthrow';
                  добавлено 23–24.11: library/node-value-rules/ — NodeValueRules (имена
                  модулей node как значения, вызовы и члены, File-классы; часть обхода
                  library/…/parts/dispatch/node-value-types), library/json-text/ — JsonText
                  (ошибка в тексте JSON и её место, перенос checkJsonText; части
                  …json-uses, …json-stringify, …json-tests), library/intl-date-rules/ —
                  IntlDateRules (опции дат Intl, отделены от IntlRules; части
                  intl/…intl, intl-options, intl-calls, date-options),
                  code/dispose-rules/ — DisposeRules (`using`, Symbol.dispose; часть
                  classes/…disposal); части обхода: library/…library-variants (перегрузки
                  библиотеки), crypto/…crypto-signs, objects/…keyed-objects,
                  library/…reflected-news (`new` класса из Constructor: какие классы туда
                  доходят — приведения в coerce, проверка в problems()),
                  generics/…requirements (требования к параметрам типа: текст, сравнение,
                  сортировка, неиспользованный Result, число аргументов конструктора,
                  захваты выражений класса, цепочки копий обобщённых функций);
                  load/json-module/ — JsonModule: импорт JSON — модуль
                  `export const json: <тип> = <литерал>` (перенос compiler/load/json_module,
                  разбор JSON свой: число без точки и `e` — int); TypeStore хранит
                  ParamWriter — какой член класса пишет параметр типа (вариантность,
                  считает TypeResolver.classInstance); NameUse.capture (CapturePlace в
                  program/scopes) — захват переменной выражением класса внутри обобщённой
                  функции: о нём сообщает вызов с конкретным типом;
                  добавлено 24.11 позже: code/expression-collector/ — ExpressionCollector (все
                  выражения тела функции, с вложенными функциями или без; им пользуются
                  DisposeRules и вывод значения `new Promise`); части обхода
                  library/…/regex/…matches (совпадение regex — объявленный `RegExpMatchArray`:
                  `m[0]` — string, `m[N]` — string | undefined, как массив в циклах и методах),
                  library/…promise-statics (`Promise.resolve`, `withResolvers`, `all`, `race`,
                  `new Promise` без типа), flow/…lengths (длины: литералы, `new`, виды байтов —
                  отделены от flow/…bounds); flow/…changes — `forgetCallChanged`: после своего
                  вызова и `await` забываются сужения переменных, которыми пользуется чужая
                  функция; flow/…effects — что забывает шаг программы (вызов, `new`, запись,
                  `await`), одинаково на месте, в теле цикла, в замыкании и в условии;
                  flow/…steps — чей это вызов (свой или library), flow/…sources — что ему дали
                  и откуда оно взято (`reachedPaths`, `withSources`), flow/…globals — какие
                  глобальные меняют функции программы; flow/type-system/…path-rules — пути
                  (`h.items`), library/type-system/…method-names — имена методов массива,
                  которые укорачивают его, читаются из array.d.tz; flow/…ranges — отрезок
                  значения из литерала массива (`elementRanges`);
                  load/loader/…files — `rejectReferences` (`/// <reference>`);
                  добавлено 24.11 вечером: library/regex-syntax/ — RegexSyntax (свой разбор
                  синтаксиса регулярного выражения, перенос regex_compile.c без сборки
                  программы) с помощниками regex-cursor/ (RegexCursor: чтение по кодовым
                  единицам), regex-escapes/ (RegexEscapes: escape, `\p{…}`, имена групп),
                  regex-classes/ (RegexClasses: классы, множества v), regex-quantifiers/
                  (RegexQuantifiers), имена свойств Unicode — regex-syntax/const;
                  load/manifest-reader/ — ManifestReader (package.json: поиск вверх, поля,
                  ошибки), load/package-graph/ — PackageGraph (корень и пакеты `file:`),
                  load/module-resolver/…packages — импорт пакета по имени; library/fetch-rules/
                  — FetchRules (литералы URL, заголовков, методов, статусов) и часть
                  library/…fetch; ModuleQuestions.isTypedLibrary — модули библиотеки на tz
                  (tz:url, tz:fetch, tz:http, tz:sync), чьи классы идут веткой программы;
                  semantic/flow/truth-rules/ — TruthRules: можно ли проверять значение
                  типа как условие (problemOf) и какой ошибкой ответить (answerOf);
                  semantic/declaration/scope-stack/ — ScopeStack: состояние обхода — стек областей
                  (значения и типы) и глубина функций; меняется только своими методами;
                  program/scopes/ — итог (types/scopes.types.tz): NameSymbol { name, kind:
                  SymbolKind, loc, target — для импорта }, NameUse { loc, name, isType,
                  symbol — нет у глобального имени }, ModuleScopes { module, uses, errors };
                  program/library/global-names/ — GlobalNames (общий экземпляр kGlobalNames):
                  таблица того, что знает сам компилятор и чего нет в файлах объявлений:
                  типы без членов (`void`, `never`, `unknown`, `object`, `Json`…), операции
                  над типами (`Record`, `InstanceType`, `Capitalize`…), типы декораторов
                  (`Constructor`…), `Symbol`, `escape` / `unescape` (отказ — на шаге
                  выражений: текст зависит от того, как их зовут), и имена без объявления
                  (`this`, `super`); kAbsentNames — имена JS, которых в tz нет, каждое с
                  причиной (AbsentReason) и пометками asValue / asType: на каком месте имя
                  получает свой ответ (`bigint` и `long` — только как тип, `BigInt`,
                  `eval`, `Proxy` — только как значение, `Error`, `WeakMap`,
                  `SharedArrayBuffer` — на обоих), и instead — что взять взамен;
                  program/module-names/ — итог связывания (types/module-names.types.tz):
                  ModuleNames { module, declared: имя → место, exports, imports, errors },
                  ModuleExport и ModuleImport ведут к NameTarget { module — id, name —
                  имя объявления в том модуле };
                  program/library/builtin-modules/ — BuiltinModules.has(путь): встроенный ли
                  модуль (`node:…`, `tz:…` или имя модуля node без приставки),
                  isNodeModule — есть ли такой в node; общий
                  экземпляр kBuiltinModules — в const/, им пользуются парсер и загрузчик;
                  program/library/library-modules/ — LibraryModules (общий экземпляр
                  kLibrary): таблицы библиотеки в const/library-modules.const.tables.tz —
                  модули-файлы (имя, файл, части, как пишется в импорте, кому виден:
                  программе, только библиотеке или только неявно), глобальные имена и их
                  модули, `Intl.Locale`, файлы встроенных объявлений;
                  load/token/ — токены, общие для лексера и парсера (TokenKind, KnownName,
                  Token — в types/token.types.tz; в token.tz — класс TokenTable: isName,
                  isKeyword, keywordKind, knownName, spelling; общий экземпляр kTokenTable — в
                  const/token.const.tz); load/lexer/ — Lexer (lexer.tz: new Lexer(source).run()
                  → LexResult { tokens, errors } из types/lexer.types.tz; ошибки лексера:
                  незакрытые комментарий, строка, шаблон, regex, лишний символ, `10n`,
                  `1abc`, `1.name`; коды символов — в const/lexer.const.tz);
                  load/parser/ — Parser (parser.tz:
                  run() по списку файлов → ParsedFile[], runDeclarations() по списку файлов
                  объявлений → ParsedDeclaration[]; что из них файл объявлений, решает тот,
                  кто зовёт; parseFile и parseDeclaration — один файл, их зовёт загрузчик;
                  ошибки лексера и парсера сливает по месту в один список; типы
                  SourceText, ParsedFile, ParsedDeclaration — в program/module/), Cursor (cursor/: позиция, откаты,
                  ошибки), LiteralReader (literal/: значения литералов по токену; неверный
                  `\x` или `\u` — в DecodedText.invalid, сообщает о нём парсер), FileParser
                  (file-parser/: грамматика; части — в parts/, по классу на
                  файл: TypeParser, ObjectTypeParser, FunctionTypeParser, ExpressionParser,
                  OperatorParser, CallParser, LiteralParser, PatternParser, StatementParser,
                  LoopParser, VariableParser, FunctionParser, ParameterParser, ArrowParser,
                  ClassParser, ModifierParser, DeclarationParser (type, interface, enum),
                  ModuleParser (import), ExportParser, …Copier (копии узлов дерева),
                  DeclarationFileParser (файл объявлений: FileParser.runDeclaration() — только import и export, после
                  ошибки пропускает до следующего import или export в начале строки); файл
                  больше 800 строк делится на части). У класса своя папка: класс — в
                  <класс>.tz, его типы — в types/<класс>.types.tz, константы — в
                  const/<класс>.const.tz; большой класс собран из частей («Большой класс
                  из частей» ниже); типы частей — по файлу на часть
                  (types/file-parser.types.<часть>.tz, там же result — ParseResult и place —
                  вид функции, место выражения, место типа); сверка деревьев с C++ — скрытая
                  `tz syntax tree|time|hold|read`; `tzparse each <файл>` проверяет каждую
                  строку как отдельный файл (для перебора испорченных программ);
                  тесты — self/test/errors/TZxxxx.tz (исходник
                  с ошибкой этого кода) + TZxxxx.err (точный вывод `tzparse check`), гоняет
                  self/test/check.cmake (регистрация — self/test/CMakeLists.txt): self/build собирает self/ и кладёт рядом
                  с tzparse папку lib с файлами library/, self/errors/<код> сверяет
                  вывод, self/codes следит, что у каждого кода из code.tz есть тест;
                  self/test/recovery/<имя>.tz + .err — несколько ошибок или ошибка среди
                  верного кода: каждая печатается один раз, следствий нет;
                  self/test/trees/<имя>.tz + .tree — верный код, в котором легко собрать
                  не то дерево: точный вывод `tzparse tree`, без ошибок; тест файла
                  объявлений — <имя>.d.tz рядом с его модулем <имя>.tz: проверяется .d.tz;
                  self/test/programs/<имя>/ — программа из нескольких файлов с главным
                  main.tz: точный вывод `tzparse load main.tz` — main.out, ошибки — main.err
                  (нет файла — ошибок быть не должно); папка с именем кода (TZ2007) — тест
                  этого кода; self/test/names/<имя>/ — такая же программа для
                  `tzparse names main.tz`, self/test/scopes/<имя>/ — для `tzparse scopes
                  main.tz`, self/test/types/<имя>/ — для `tzparse types main.tz`;
                  перебор языка — self/test/*.py (тесты self/test/<скрипт>, метка
                  enumeration, идут минуты; `ctest -LE enumeration` — без них): скрипт
                  строит программы вместе с ответом, которого ждёт от парсера, и выходит
                  с 1, когда ответ другой. exprgen — выражения, stmtgen — инструкции,
                  typegen — типы, declgen — объявления и модули, dfilegen — файлы
                  объявлений (у этих пяти ответ — дерево), wronggen — ошибка каждого кода
                  в разных местах (ответ — ровно эта ошибка), mutgen — один испорченный
                  токен (парсер не падает и не виснет); правила в скриптах — из
                  грамматики ECMAScript/TypeScript и docs/, не из кода парсера. Восстановление
                  после ошибки — Cursor.recoverStatement: пропускает остаток инструкции до
                  `;` или новой строки с началом инструкции, блоки `{...}` — целиком, и
                  закрывает скобки `{`, которые инструкция открыла до ошибки; инструкция,
                  которая дошла до своей `;` и не оставила открытых `(` и `[`, окончена —
                  следующая на той же строке разбирается (`a = ; b = ;` — две ошибки); после
                  пропущенной `;` разбор идёт с найденного слова, если с него начинается
                  действие (`имя =`, `имя(`, `имя.`, `имя++`), иначе остаток пропускается;
                  после ошибки на месте типа в дереве стоит узел вида TypeRefKind.Invalid, а не
                  имя типа с пустым именем
tests/ docs/ bench/ examples/ third_party/
```

`src/` больше нет. Тема, у которой есть код нескольких видов, лежит в нескольких деревьях под одним
именем: `node:crypto` — `compiler/semantic/library/crypto/` (проверка), `compiler/lower/library/crypto/`
(IR), `runtime/library/crypto/` и `library/crypto/`.

### Большой класс из частей

С 28 декабря 2026 года, решение пользователя: вместо `partial class` большой класс собирают из
отдельных классов. Правило языка — docs/ownership.md, раздел 6, «Хозяин внутри своей части».

```
load/parser/file-parser/
  file-parser.tz           FileParser: то, что зовут снаружи (run, runDeclaration, takeTokens)
  parser-composition.tz    ParserComposition: создаёт контекст и все части
  parser-context.tz        ParserContext: общее состояние (курсор, импорты, место разбора)
  parts/loop-parser.tz     LoopParser и остальные части, по классу на файл
```

- Снаружи виден только главный класс. Он держит `…Composition` в закрытом поле и отвечает за
  открытые методы.
- `…Composition` создаёт части. Методов в ней нет.
- `…Context` хранит состояние, которым пользуется больше одного класса. Поле, которое нужно одному
  классу, лежит в нём и закрыто; значение для него часть получает в конструкторе
  (`new LibraryLoader(this, libraryDirectory)`). Методы есть только такие, которые работают с одним
  состоянием (`AstFlattenerContext.takeTree`). Где общих полей меньше восьми, контекста может не
  быть: поля стоят прямо в композиции.
- Часть получает композицию в конструкторе (`private readonly parserComposition:
  ParserComposition`) и зовёт соседей через неё: `this.parserComposition.typeParser.type()`.
  Метод, который не зовут соседи, закрыт.
- `public` у полей и конструкторов не пишут (docs/style.md, раздел 4).
- Поле называется так же, как его класс: `loopParser: LoopParser`. Импорты, поля и строки
  конструктора композиции стоят по длине, при равной длине — по алфавиту.
- Часть не создаёт своих частей и не трогает композицию в конструкторе (TZ4098).

Так устроены 22 класса: FileParser, Lexer, Loader, AstFlattener, ModuleResolver, ManifestReader,
AstTree, ModuleBinder, ScopeTraversal, ActsReader, ActsCheck, ActsInliner, ActsColors, RegexNative,
KnowledgePass, KnowledgeAnswers, KnowledgeSource, LspServer, LspFeatures, McpServer, Dumper,
TypeStore.

Ещё семь классов (29 декабря 2026 года) создают свои части сами, без `…Composition`:
ExpressionTypes, TypeSystem, OwnershipCheck, Lowering, ForeignFields, ClassValues, SharedValues.

```
semantic/ownership/ownership-check/
  ownership-check.tz           OwnershipCheck: открытые поля, контекст, все части, run и другие
                               методы, которые зовут снаружи
  ownership-check-context.tz   OwnershipCheckContext: общее состояние частей
  parts/call-ownership.tz      CallOwnership и остальные части, по классу на файл
```

- Причина — открытые поля. Код снаружи читает `values.types.store` и забирает значение целиком:
  `return foreign.values`. Из закрытой композиции поле не забрать, а геттеров в tz нет.
- Часть получает сам класс: `constructor(private readonly ownershipCheck: OwnershipCheck)`, соседа
  зовёт `this.ownershipCheck.returnOwnership.walkReturn(...)`.
- Журнал ошибок `errors` лежит прямо в классе, а не в контексте. Модель памяти различает только поля
  верхнего уровня: запись в `context.errors` во время обхода списка из того же контекста она не
  доказывает, и программа не собирается.
- У ExpressionTypes и TypeSystem своих методов нет, снаружи зовут части:
  `types.typeConversion.converts(from, to)`. Таких методов почти тысяча, пересказывать их в главном
  классе негде.
- Часть, которая создаётся в чужой папке, там и лежит: `semantic/flow/expression-types/parts/`,
  `semantic/library/type-system/parts/`.

`partial class` в компиляторе больше нет.

## Сейчас

Полная карта — строка на каждую папку `compiler/` — [compiler-map.md](compiler-map.md); тест
`docs/compiler_map` следит, чтобы в ней были все папки. Ниже — обзор.

```
compiler/
  CMakeLists.txt     все .cpp под compiler/ по маске; main.cpp — вход tz
  pipeline/          build_options/, runtime_files/;
                     check_program/ — checkProgram: загрузка и шаги двух фасадов —
                       semantic (проверка по месту) и interprocedural (проверки всей программы)
  semantic/          движок типов; semantic_external.{h,cpp} — фасад SemanticExternalFacade;
                     semantic_types.{h,cpp} — SemanticTypes; semantic_parts/ — SemanticParts,
                     сборка всех частей; папки по ярусам: infer/ library/ → bodies/ → flow/
                     declare/ → generics/ → types/ names/ → semantic_state/ (закрытое
                     хранилище групп данных); вверх через интерфейс — только Completer
  interprocedural/   после движка, по всей программе: wide_writes/ (внутри flow_graph/)
                     load_order/ unused_functions/ async_local_storage_checker/ pool_checker/
                     held_value_checker/ overflow/
  cli/               папка на слово команды tz (build/ run/ knowledge/ lsp/ mcp/ licenses/
                     version/ init/ add/ remove/ update/ port/); разбор и помощники — command_line/;
                     build/build_command/ — BuildCommand: tz build, buildProgram (от
                     проверенной программы до exe) и --explain-parallel
  program/           program/, module/, source_file/, program_inventory/ (опись после проверки),
                     builtin_declarations/ (встроенные тексты из library/*.tz), ast/ (по папке на
                     узел; ast.h — все разом; ast_cloner/ — копии generic), ast_walker/,
                     symbols/ (+ completer/), types/, library/ (справочники тем без проверки),
                     to_utf8/, diagnostic/, diagnostics/, errors/
  result/            result/, ok/, err/
  load/              load_pass/, loader/, module_resolver/, library_modules/ (+ встроенные тексты),
                     library_files/, source_overlay/, json_module/, partial_classes/, lexer/,
                     token/, literal_text/, parser/ и его части
  parallel/          parallel_pass/, analysis/ (общее), pieces/, code_walk/, expr_walk/, call_walk/,
                     call_resolver/, alias_analysis/, escape_scan/, library_effects/,
                     builtin_effects/, conflicts/, parallel_analysis/, explainer/,
                     explain_names/, explain_titles/
  memory/            memory_pass/, memory_plan/ (MemoryPlan), memory_analysis/, cycle_scanner/ (+
                     cycle_exprs/, cycle_escapes/), cycle_finder/, held_members/, owner_scanner/,
                     store_scanner/ (+ store_stmts/, store_exprs/, store_calls/)
  lower/             lower_pass/, lowering/ (Lowering), module_builder/, runtime_functions/,
                     function_builder/, function_frame/, layouts/; expr/ stmt/ values/ objects/
                     functions/ classes/ types/ errors/ iterators/ async/ memory/;
                     library/ — library_lowerer/ (интерфейс), lowerer_registry/, <тема>/
                     (<тема>_library_lowerer/ и классы IR)
  optimize/          optimize_pass/, runtime_linker/, target/
  emit/              emit_pass/, object_file/, file_writer/, ir_writer/
  link/              link_pass/, linker/, licenses/, licenses_pass/
  packages/          по классу на папку: manifest/, lock/, resolver/, package_graph/, jsr_client/,
                     git_client/, http_client/, json_parser/, scanner/, port/, project_packages/…
  knowledge/         записи о программе для редактора и ИИ: knowledge_pass/, knowledge_answers/…
  lsp/               tz lsp: lsp_server/, lsp_check/ (дочерняя проверка), lsp_features/…
  mcp/               tz mcp: mcp_server/
runtime/
  core/              tzrt/ (только общее: TZ_HOT, дескрипторы типов, раскладки), output/ (← tzrt.c),
                     alloc/ group/ publish/ closure/ string/ unicode/ number/ array/ object/ map/
                     unknown/ error/ async/ io/ parallel/ — у каждого модуля свой заголовок, файл
                     подключает те, чьи имена берёт
  library/           темы: async_hooks bytes child_process console crypto date decimal events fs
                     http intl json math net os path process reflect regex stream sync tls
                     tz_modules;
                     fs/ — fs, fs_errors, fs_sync, fs_dirs, fs_async, fs_async_dirs, stdin,
                     readline, fs_stream (← fs.c); json/ — json, json_values, json_parse,
                     json_stringify (← json.c)
library/             по теме на папку; stream/stream.tz (класс Stream со всей работой потока)
                     и его части stream_duplex.tz, stream_pipeline.tz
```

Что не так, как в цели, и почему:

- **`enum Builtin` остался.** Вызов темы несёт `call->builtin`, а не `call.feature` и `call.op`;
  `LowerPass` находит тему вызова через `LowererRegistry::find(builtin)`. Значения `Builtin`
  встречаются в 147 файлах (2249 мест), по ним идут 71 `switch`, а несколько проверок сравнивают
  значения по порядку (`b >= Builtin::ArrForEach && b <= Builtin::ArrSortWith`): заменить их на
  списки операций тем — отдельный шаг со своей проверкой.
- **`Lowering` держит общее состояние прохода** — поля, которые нужны многим классам (`lowering.h`),
  а не только ссылки. У движка `semantic/` состояние разложено по группам `semantic_state/`.
- **Крючки тем** — те, что понадобились: `prepare`, `declare`, `checkAnyCall`, `checkStaticCall`,
  `checkMethodCall`, `methodReceiver`, `checkClassMethodCall`, `checkValueMethodCall`,
  `checkFunctionCall`, `checkLibraryCall`; для встроенных модулей —
  `exportFound` (есть ли такое имя у модуля), `checkModuleCall` (вызов `join` из `node:path`),
  `checkModuleValue` (`sep`, `EOL`) и `checkModuleMember` (`constants.F_OK`).
  `builtin_modules` знает только имена модулей `node:*` и `tz:io` и привязывает импорты, а что
  делает модуль, решает его тема: `path`, `os`, `fs` (`fs`, `fs/promises`, `readline`, `tz:io`),
  `child_process`, `crypto`, `process`, `bytes` (`node:buffer`). Свойства, операторы, литералы,
  рантайм и библиотеки тем пока в ядре.
- **`node:stream` — части одного модуля.** `stream.tz` разрезан на пять файлов, но загрузчик
  читает их как один модуль (`kModuleParts` в `compiler/load/library_modules/`): у них одна область
  видимости, как у одного файла, а компилятор узнаёт классы `node:stream` по модулю.
- **Классы больше ~400 строк** ещё есть: `Type` (`type.cpp`, 1180 — его фабрики),
  `FilePort` (848) и десяток файлов по 500–600 строк; функции по 200–450 строк — большие `switch`
  по `Builtin`, которые уйдут вместе с ним.
- **Конвейер** — как в разделе «Конвейер» (11 ноября): прослоек `XxxPass` над фасадом и кругов
  карт событий больше нет.

### Движок `semantic/` (9 ноября)

- **Фасад.** `SemanticExternalFacade` (`semantic/semantic_external.h`) — единственный вход в движок,
  берёт `Program`; наружу один метод `run()` — `Result<void, ItemList<Diagnostic>>`: `ok()` без
  значения, `err` — всё найденное движком. Внутри закрытые шаги `collectDeclarations`,
  `findRecursion`, `checkModuleCode`, `checkGenericCopies`, `finishProgram`, каждый отдаёт
  `Diagnostics::ResultTaken`; `run()` складывает найденное шагами. `finishProgram` ещё отдаёт
  инвентарь и хранилище расширений в `SourceFile::inventory` и дописывает поздние классы в
  `file.items`. Фасад только перечисляет шаги, пишут в хранилища части.
  `InterproceduralExternalFacade` (`interprocedural/interprocedural_external.h`) берёт `Program` и
  флаг проверки переполнений; закрытых шагов у него нет: `run()` сам по очереди создаёт
  проверяльщиков — `LoadOrder`, `UnusedFunctions`, `AsyncLocalStorageChecker`, `PoolChecker`, `WideWrites`
  и, если флаг включён, `OverflowCheck` — и складывает их результаты. Отдаёт
  `Result<void, ItemList<Diagnostic>>`: `err` — всё найденное (ошибки и за ними подсказки
  переполнений), `ok()` — ничего не найдено. Каждый проверяльщик сам отдаёт `Result` только с тем,
  что нашёл: функции отдают найденное обычным списком, своего `Diagnostics` ни у кого нет
  (`HeldValueChecker` обходит программу стеком шагов, найденное отдают шаги и хуки наследников);
  общий `program.diags` они не трогают, код библиотеки отсеивают по `LibraryRanges`.
- **Вопросы о типах снаружи** — `SemanticTypes` (`semantic/semantic_types.h`: `awaitedType`,
  `copiesIntoRecord`, `isImplicitlyConvertible`, `narrowingsOf`) для `lower/` и `interprocedural/`.
  Общее у движка и `LoadOrder` — в `program/`: цепочка загрузки `LoadChain`
  (`program/module/load_chain/`), литерал decimal — `DecimalLiteral::fromExpr`.
- **Части создаёт сборка.** `SemanticParts` (`semantic/semantic_parts/`) один раз создаёт все 165
  частей открытыми полями; каждая часть берёт соседей у сборки в теле своего конструктора
  (поля-указатели), поля сборки берут только конструкторы частей и фасад. Правила — [code_style.md](code_style.md),
  раздел «Части движка `semantic/`».
- **Ярусы — раскладка, а не направление вызовов.** Папки: `infer/`, `library/` → `bodies/` →
  `flow/`, `declare/` → `generics/` → `types/`, `names/` → `semantic_state/`. Части зовут друг
  друга по кругу (большая часть папок движка — один узел по `#include`), поэтому друг друга не
  создают. Вверх через интерфейс — только `Completer` (`program/symbols/completer/`, реализует
  `semantic/infer/return_completer/`).
- **Темы библиотеки — прямыми вызовами.** `Feature`, `FeatureRegistry` и классы `<Тема>Feature`
  убраны: `CallChecker`, `BuiltinModuleChecker` и фасад зовут проверяльщики тем прямо (`if` по
  глобальному имени, типу получателя или модулю, порядок виден в коде). Таблицы экспортов модулей —
  `switch` в `BuiltinModuleChecker::moduleExport`, общая ошибка — `ModuleExportFoundError`
  (`semantic/library/builtin_modules/module_export_errors/`).
- **Движок не подключает** `load/`, `lower/` и прочие проходы — только `program/`, `result/`,
  `union/`. Встроенные тексты на tz (`library/core/prelude.d.tz`, `core/iterate.tz`,
  `fs/fs_errors.d.tz`, `crypto/crypto_errors.d.tz`, `child_process/child_errors.d.tz`) разбирает
  `LoadPass` в `SourceFile::builtins`; копии функций и generic-классов делает `AstCloner`
  (`program/ast/ast_cloner/`) из чистого двойника, который `Parser::parseSourceFile` откладывает
  сразу после разбора (`FunctionDecl::pristine`, `ClassDecl::pristine`).
- **Движок не пишет в программу.** Факты для понижения и анализов (`usesAsync`, подтипы, виды,
  копии generic, `nativeError`, поздние классы…) копит `InventoryStore`; в конце `finishProgram`
  движок сам кладёт их в `SourceFile::inventory` (`ProgramInventory`, `program/program_inventory/`)
  вместе с `WideningStore` — до межпроцедурных проверок.
- **Тип возврата по требованию.** У `FuncSymbol` поле `ret` закрыто: `getReturnType()` достраивает
  тип через `Completer`, `getKnownReturnType()` читает без вывода, `hasReturnType()`.
- **Понижение тем.** `LibraryLowerer` (`lower/library/library_lowerer/`) и `LowererRegistry`;
  у каждой темы — `<Тема>LibraryLowerer`.

## Конвейер

Сборка — две функции: `checkProgram` (`pipeline/check_program/`) и `BuildCommand::buildProgram`
(`cli/build/build_command/`). Решено 11 ноября.

```cpp
ResultCheckedProgram checkProgram(Program &program, const BuildOptions &options) {
  LoadPass load(program, options);
  auto loaded = load.run();
  if (loaded.isErr()) {
    return err(loaded.error());
  }

  ItemList<Diagnostic> diagnostics;
  SemanticExternalFacade semantic(program);
  auto semanticChecked = semantic.run();
  if (semanticChecked.isErr()) {
    diagnostics.append(semanticChecked.error());
  }

  InterproceduralExternalFacade interprocedural(program, options.overflow);
  auto interproceduralChecked = interprocedural.run();
  if (interproceduralChecked.isErr()) {
    diagnostics.append(interproceduralChecked.error());
  }
  if (!diagnostics.empty()) {
    return err(diagnostics);
  }

  return ok();
}
```

Что здесь видно:

- **Остановки.** После загрузки — при ошибках дальше не идём. Остальные шаги идут все, ошибки
  каждого добавляются в общий список: за один запуск видно ошибки объявлений, тел, копий и
  проверок всей программы, и тесты `tests/errors` ждут их в одном прогоне.
- **Кругов нет.** Карты событий без явного типа выводятся за один проход (docs/events.md, раздел 2).
- **Предупреждения и подсказки** дают только проверка переполнений и компоновщик. `checkProgram`
  отдаёт `Result<void, std::vector<Diagnostic>>`: в `err` лежит всё найденное, и вид у каждой
  записи свой (`Diagnostic::kind`: ошибка, предупреждение, подсказка), подсказки — в конце.
  Провал — только если среди них есть ошибка: `Diagnostics::hasErrors`. Компоновщик пока отдаёт
  `BuiltProgram::warnings`.
- **Проходы без ошибок** (`parallel`, `memory`) отдают свой результат.

| Проход | Берёт | Меняет или отдаёт | Откуда сейчас |
|---|---|---|---|
| `LoadPass` | файл, пакеты | `Program`: модули, деревья | `load/loader/`, `load/lexer/`, `load/parser/`, `packages/` (подготовка пакетов) |
| `DeclarePass` | темы | `Program`: классы, функции, типы, импорты | начало `Sema::check`, `sema_decls.cpp`, `sema_modules.cpp` |
| `InferPass` | — | `Program`: циклы вызовов | `Sema::findCycles`, `sema_infer.cpp` |
| `CheckPass` | темы | `Program`: тип каждого выражения, чьи вызовы | тела в `Sema::check`, большая часть `sema*.cpp` |
| `InstancesPass` | — | `Program`: копии generics, поздние классы | `walkLateClasses`, `walkInstances`, `walkConstructorCalls` |
| `WholeProgramPass` | — | `Program`: порядок загрузки, неиспользуемое, номера классов | конец `Sema::check`, `sema_widen.cpp` |
| `OverflowPass` | — | предупреждения | `check/overflow/` |
| `ParallelPass` | — | `ParallelPlan` | `check/parallel/` |
| `MemoryPass` | — | `MemoryPlan`: группы, владение | анализ в `codegen_cycles.cpp` |
| `LowerPass` | темы, планы | `llvm::Module` | `lower/codegen/`, `library/*/codegen/` |
| `OptimizePass` | опции | рантайм в IR, оптимизация | `cli/driver/driver.cpp`: `linkRuntime`, `runPasses` |
| `EmitPass` | опции | объектный файл | `cli/driver/driver.cpp`: `emitObjectFile` |
| `LinkPass` | темы | exe | `link/linker/`, библиотеки тем |

## Ошибки и `Result`

```
compiler/result/
  result/        Result<T, E>: значение или ошибка; isOk, isErr, value, error
  ok/            Ok<T> и ok(value)
  err/           Err<E> и err(error)
compiler/program/
  diagnostic/    Diagnostic: место (llvm::SMLoc, как сейчас), вид (ошибка, предупреждение,
                 заметка), текст
  errors/        Errors: что нашёл проход; в if — есть ли ошибки; add
```

`Diagnostics` с записью и повтором (для кругов карт событий) уходит: круг просто выбрасывает свои
`Errors`. Печатает ошибки `cli`, а не проходы.

## Данные: `compiler/program/`

То, что идёт по конвейеру. Проходы общаются только через это.

```
compiler/program/
  program/          Program: модули, символы, типы и то, что нашли проходы
  module/           Module: файл программы, его импорты и экспорты (← ast.h)
  ast/              по папке на узел (~40 узлов, ← ast.h, 2299 строк):
    expr/ number_expr/ string_expr/ template_expr/ name_expr/ member_expr/ index_expr/
    call_expr/ new_expr/ binary_expr/ unary_expr/ assign_expr/ function_expr/ class_expr/
    object_expr/ array_expr/ await_expr/ yield_expr/ cast_expr/ ...
    stmt/ block_stmt/ var_decl_stmt/ if_stmt/ for_stmt/ for_of_stmt/ while_stmt/ switch_stmt/
    try_stmt/ return_stmt/ throw_stmt/ ...
    function_decl/ class_decl/ interface_decl/ type_alias_decl/ enum_decl/ import_decl/ ...
    pattern/ decorator/ type_ref/
  types/            по папке на вид типа (← sema/types.h, types.cpp):
    type/ type_context/ numeric_type/ union_type/ object_type/ class_type/ function_type/
    array_type/ dict_type/ promise_type/ iterator_type/ ...
  symbols/          var_symbol/ func_symbol/ class_symbol/ scope/
  findings/         что проходы оставляют следующим:
    generic_instances/  копии generics (общие для check и instances)
    unused_functions/   (← SourceFile::unusedFunctions)
    program_flags/      usesAsync, usesTls, topLevelAwait… (← поля SourceFile)
  diagnostic/ errors/
```

Что записывает проход, кроме типов: в вызов — его тему и операцию (`call.feature`, `call.op`)
вместо `call->builtin`.

## Проходы: `compiler/<проход>/`

У каждого прохода — класс прохода и его маленькие классы. Общее для классов одного прохода —
`Checker` у `check`, `Lowering` у `lower`: класс без логики, только ссылки на `Program`, `Errors`,
темы и на другие классы прохода (`checker.exprs().check(e)`). Состояние, которое сейчас лежит в
полях `Sema` (145) и `CodeGen` (173), расходится по классам, которым оно нужно.

### `load/` ← `load/loader/` (807), `load/lexer/` (850), `load/parser/` (3670)

```
load_pass/          LoadPass: вход и пакеты → модули Program
module_loader/      ModuleLoader: файлы программы по импортам, правила .tz
module_resolver/    ModuleResolver: путь импорта → файл, пакет или встроенный модуль
lexer/ token/       Lexer, Token
token_cursor/       TokenCursor: peek, accept, expect, synchronize, rewind (← Parser)
source_parser/      SourceParser: файл целиком
stmt_parser/        StmtParser: if, while, for, switch, return, throw, try, break
var_parser/         VarParser: let, const, деструктуризация
expr_parser/        ExprParser: от последовательности до первичных
template_parser/    TemplateParser: шаблонные строки
function_parser/    FunctionParser: функции, параметры, стрелки, async
class_parser/       ClassParser: классы, члены, декораторы
decl_parser/        DeclParser: type, interface, enum
module_parser/      ModuleParser: import, export
type_parser/        TypeParser: типы, кортежи, функции, отображённые типы, аргументы типов
pattern_parser/     PatternParser: образцы деструктуризации
template_copier/    TemplateCopier: новый разбор тела для копий generics (← parse*Copy)
```

### `declare/` ← начало `Sema::check`, `sema_decls.cpp` (705), `sema_modules.cpp` (808)

```
declare_pass/       DeclarePass
prelude/            Prelude: Error и его виды (← declarePrelude, declareErrorClass)
module_declarer/    ModuleDeclarer: функции и типы каждого файла (← declareModules)
import_binder/      ImportBinder: импорты к экспортам (← bindImports, useModule)
alias_declarer/ interface_declarer/ enum_declarer/ constant_folder/   (← sema_decls.cpp)
class_declarer/     ClassDeclarer: классы, их поля и методы, цепочки наследования
write_collector/    WriteCollector: какие поля где-то пишутся (← assignedFields_)
function_names/     FunctionNames: что упоминают функции (← collectNames, namesInFunctions_)
metadata_writers/   MetadataWriters: кто пишет метаданные (← findMetadataWriters)
```

Классы тем (`SystemError`, `Stats`, `Hash`…) объявляет крючок `declare` их темы,
а не `Prelude`.

### `infer/` ← `Sema::findCycles`, `sema_infer.cpp` (478)

```
infer_pass/         InferPass
call_cycles/        CallCycles: циклы вызовов функций без типа возврата (Тарьян)
return_inferrer/    ReturnInferrer: тип возврата по return; check зовёт его и сам, когда
                    вызов нужен раньше тела
```

### `check/` ← `sema.cpp` (5339) и большинство `sema_*.cpp`

```
check_pass/         CheckPass: верхний уровень файлов, тела функций, поднятые функции
checker/            Checker: ссылки на всё общее прохода
scopes/             Scopes, BlockNames: видимые имена (← pushScope, blockNames_)
expr/
  expr_checker/       ExprChecker: какому классу отдать выражение
  call_checker/       CallChecker: вызовы функций, методов, конструкторов; вызовы тем — темам
  member_checker/ index_checker/ name_checker/ literal_checker/ template_checker/
  binary_checker/ unary_checker/ assign_checker/ logical_checker/
  argument_checker/   ArgumentChecker: аргументы по параметрам (← sema_arglist.cpp)
  truth_checker/      TruthChecker: что может быть условием (← sema_truth.cpp)
stmt/
  stmt_checker/       StmtChecker: какому классу отдать оператор
  var_checker/ if_checker/ loop_checker/ switch_checker/ jump_checker/ label_checker/
  return_checker/ try_checker/
flow/
  flow/               Flow: что известно в этой точке (← sema_flow.cpp)
  facts/              Facts: факты для доказательств индексов (← facts.cpp)
  narrowing/          Narrowing: сужение объединений (← sema_union.cpp, часть)
  predicate_checker/  PredicateChecker: x is T, asserts, факты из функций (← sema_predicate.cpp)
types/
  type_resolver/      TypeResolver: TypeRef → Type
  type_relations/     TypeRelations: что во что входит, расширение (← sema_typeops.cpp)
  conditional_types/  ConditionalTypes: T extends X ? A : B, infer (← sema_conditional.cpp)
  destination/        Destination: тип литерала по тому, куда он идёт (← sema_destination.cpp)
  union_checker/      UnionChecker: поля и методы объединений (← sema_union.cpp)
  unknown_checker/    UnknownChecker: unknown и object (← sema_unknown.cpp)
values/
  number_methods/ string_methods/ array_methods/   методы значений (← sema_builtins.cpp)
objects/
  object_checker/     ObjectChecker: литералы, spread, Object.keys (← sema_object.cpp)
  dict_checker/       DictChecker: Record, Map, Set (← sema_dict.cpp)
functions/
  closure_checker/    ClosureChecker: замыкания, захват (← sema_closure.cpp)
  tail_calls/         TailCalls: где хвостовой вызов гарантирован
classes/
  class_checker/      ClassChecker: тела классов, поля, this (← sema_class.cpp)
  static_checker/     StaticChecker: статические члены
  overload_resolver/  OverloadResolver: какой вариант метода зовётся
  inherit_checker/    InheritChecker: extends, super, override, implements (← sema_inherit.cpp)
  class_value_checker/ ClassValueChecker: классы как значения, примеси (← sema_classvalue.cpp)
  decorator_checker/  DecoratorChecker: декораторы и их порядок (← sema_decorate.cpp)
generics/
  type_arg_inferrer/  TypeArgInferrer: аргументы типа из вызова (← sema_generic.cpp)
  generic_instantiator/ GenericInstantiator: копия функции под типы (← sema_generic.cpp)
  alias_instantiator/ AliasInstantiator: обобщённые псевдонимы
  generic_class_instantiator/ (← sema_generic_class.cpp)
errors/
  throw_checker/      ThrowChecker: throw, try, catch (← sema_error.cpp)
iterators/
  generator_checker/  GeneratorChecker: function*, yield (← sema_iter.cpp)
  iterable_checker/   IterableChecker: Iterable<T> (← sema_iterable.cpp)
async/
  async_checker/      AsyncChecker: async-функции, await, забытые Promise (← sema_async.cpp)
  promise_checker/    PromiseChecker: Promise.all и остальное статическое
  timer_checker/      TimerChecker: setTimeout, очереди
```

### `instances/`, `whole_program/`

```
instances/
  instances_pass/     InstancesPass
  late_classes/       LateClasses: классы из class-выражений (← walkLateClasses)
  constructor_calls/  ConstructorCalls (← walkConstructorCalls)
whole_program/
  whole_program_pass/ WholeProgramPass
  load_order/         LoadOrder: чтение до загрузки файла (← checkLoadOrder)
  unused/             Unused: неиспользуемые функции (← findUnused)
  wide_writes/        WideWrites: запись через более широкий тип (← sema_widen.cpp, 1347)
  untyped_globals/    UntypedGlobals (← reportUntyped)
  class_numbering/    ClassNumbering (← numberClasses)
  reflection_finisher/ ReflectionFinisher (← finishReflection)
```

### `overflow/` ← `overflow.cpp` (4099)

```
overflow_pass/      OverflowPass
value_range/        ValueRange: пределы значения
range_analysis/     RangeAnalysis: пределы по всей программе
call_ranges/        CallRanges: пределы через вызовы
loop_ranges/        LoopRanges: счётчики циклов
overflow_warnings/  OverflowWarnings: где предупредить и что предложить
```

### `parallel/` ← `parallel.cpp` (4674), `parallel.h`

```
parallel_pass/      ParallelPass
pieces/             Pieces: куски async-кода
access_analysis/    AccessAnalysis: что каждый кусок читает и пишет
conflicts/          Conflicts: какие куски не могут идти вместе
parallel_plan/      ParallelPlan: что идёт параллельно (← ParallelPlan)
explainer/          Explainer: --explain-parallel
```

### `memory/` ← анализ из `codegen_cycles.cpp` (3337)

```
memory_pass/        MemoryPass
cyclic_types/       CyclicTypes: какие типы образуют циклы
groups/             Groups: группы объектов в циклах
ownership/          Ownership: выход структуры из функции, владение
memory_plan/        MemoryPlan: что из этого нужно lower
```

### `lower/` ← `codegen.cpp` (3420) и остальные `codegen_*.cpp`

Подпапки — те же, что у `check/`: построение IR для части языка лежит там же, где её проверка.

```
lower_pass/         LowerPass
lowering/           Lowering: ссылки на всё общее прохода (← CodeGen.h, только состояние)
module_builder/     ModuleBuilder: порядок — объявления, глобальные, функции (← generate)
runtime_functions/  RuntimeFunctions: объявления функций рантайма (← declareRuntime)
layouts/            Layouts: раскладки объектов, дескрипторы типов
expr/ stmt/         по классу на вид выражения и оператора, как в check/
values/             number_lowerer/ string_lowerer/ array_lowerer/ (← codegen_array.cpp, …)
objects/            object_lowerer/ dict_lowerer/ (← codegen_object.cpp, codegen_dict.cpp)
functions/          closure_lowerer/ tail_call_lowerer/ (← codegen_closure.cpp, codegen_tail.cpp)
classes/            class_lowerer/ vtables/ itables/ decorator_lowerer/ inherit_lowerer/
types/              union_lowerer/ unknown_lowerer/
errors/             throw_lowerer/ may_throw/ stack_check/ (← codegen_throw.cpp, 1710)
iterators/          generator_lowerer/ async_generator_lowerer/
async/              state_machine/ promise_lowerer/ timer_lowerer/ (← codegen_async.cpp, 1779)
memory/             ref_counts/ group_lowerer/ (← codegen_cycles.cpp, IR)
```

### `optimize/`, `emit/`, `link/` ← `cli/driver/driver.cpp` (679), `link/linker/`, `link/licenses/`

```
optimize/
  optimize_pass/      OptimizePass: рантайм в IR и оптимизация
  runtime_linker/     RuntimeLinker: что копировать из tzrt.bc (TZ_HOT)
  target/             Target: машина под цель
emit/
  emit_pass/          EmitPass: объектный файл
link/
  link_pass/          LinkPass: lld, рантайм и библиотеки тем
  lld_linker/         LldLinker (← linker.cpp)
  linked_projects/    LinkedProjects: что вошло в exe, для tz licenses (← licenses.cpp)
```

## Темы библиотеки: `compiler/library/`, `runtime/library/`, `library/`

Цель 25 октября. С 9 ноября C++-часть тем разложена по проходам: проверка —
`compiler/semantic/library/<тема>/`, IR — `compiler/lower/library/<тема>/`, справочники без
проверки — `compiler/program/library/<тема>/` (раздел «Сейчас», «Движок `semantic/`»).

Тема — то, что программа берёт из глобального имени или модуля. У темы одно имя во всех трёх
деревьях; в каждом лежит её код своего вида.

```
compiler/library/
  feature/            Feature: крючки темы
  feature_registry/   FeatureRegistry: список тем; поиск по глобальному имени и модулю
  tz_modules/         TzModules: встроенные модули, написанные на tz, declare function и tz:intrinsics
                      (← sema_library.cpp, codegen_library.cpp)
  <тема>/
    <тема>_feature/   <Тема>Feature: какие крючки и где они
    ...               классы проверки, IR, объявлений
runtime/library/
  <тема>/<модуль>/    её рантайм на C, по папке на модуль
library/
  <тема>/             её код на tz
```

### Крючки

У каждого крючка есть пустая версия по умолчанию:

| Крючок | Проход | Что делает | Кому нужен |
|---|---|---|---|
| `globals`, `modules` | все | имена: `Math`, `node:crypto` | всем |
| `declare` | declare | свои классы и типы: `SystemError`, `Hash`, `Buffer` | fs, crypto, bytes, child_process, events, stream… |
| `checkCall`, `lowerCall` | check, lower | вызовы её функций: `Math.max`, `readFileSync` | всем |
| `checkMethod`, `lowerMethod` | check, lower | методы её типов: `buf.toString()`, `d.getTime()` | bytes, date, regex, decimal, json, result… |
| `checkProperty`, `lowerProperty` | check, lower | чтения: `Math.PI`, `process.argv` | math, process, crypto |
| `checkOperator`, `lowerOperator` | check, lower | операторы над её типом: `a + b` у `decimal` | decimal |
| `checkLiteral` | load, check | свои литералы: регулярки, точные `decimal` | regex, decimal |
| `afterCheck` | check | нужен ли ещё круг | events (карты из `emit`) |
| `narrow` | check | сужение после вызова: `setEncoding` | stream |
| `runtime` | link | модули на C, только если тема использована | всем с рантаймом |
| `link` | link | библиотеки: libcrypto, прямой или полный слой | crypto, tls |
| `lib` | load | файлы на tz | events, stream, http, crypto… |

Вместо `enum Builtin` на ~500 значений у каждой темы — свой список операций; в вызове лежат
`call.feature` и `call.op`.

### Список

Классы — в `compiler/library/<тема>/`, рантайм — модули в `runtime/library/<тема>/`, код на tz — в
`library/<тема>/`.

| Тема | Классы | Рантайм | tz | Откуда классы |
|---|---|---|---|---|
| `console` | `ConsoleFeature`, `ConsoleChecker`, `ConsoleLowerer` | `inspect` | | `sema.cpp`, `codegen_builtins.cpp` |
| `math` | `MathFeature`, `MathChecker`, `MathLowerer` | `math` | | `sema_builtins.cpp`, `codegen_builtins.cpp` |
| `json` | `JsonFeature`, `JsonChecker`, `JsonTypeChecker` (`JSON.parse<T>`), `JsonLowerer` | `json` (→ `parse`, `stringify`, `typed`) | | `sema_json.cpp`, `codegen_json.cpp` |
| `decimal` | `DecimalFeature`, `DecimalChecker`, `DecimalOperators`, `DecimalLiteral`, `DecimalLowerer` | `decimal` | | `sema_decimal.cpp`, `codegen_decimal.cpp`, `decimal_literal/` |
| `result` | `ResultFeature`, `ResultChecker`, `SafeTryChecker`, `ResultAsyncChecker`, `ResultLowerer` | | | `sema_result.cpp`, `codegen_result.cpp`, часть `sema_async.cpp` |
| `reflect` | `ReflectFeature`, `MetadataChecker`, `ReflectChecker`, `ReflectLowerer` | `reflect`, `meta` | | `sema_reflect.cpp`, `codegen_reflect.cpp` |
| `weakref` | `WeakRefFeature`, `WeakRefChecker` | | | `sema_weak.cpp` |
| `regex` | `RegexFeature`, `RegexLiteral`, `RegexChecker`, `RegexLowerer`, `regex_native/` (машинный код) | `regex`, `regex_compile` | | `sema_regex.cpp`, `codegen_regex.cpp`, `codegen_regex_native.cpp` (2310), `regex_syntax/` |
| `date` | `DateFeature`, `DateChecker`, `DateLowerer` | `date`, `date_parse`, `date_zone`, `date_format` | | `sema_date.cpp`, `codegen_date.cpp`, `date_syntax/` |
| `intl` | `IntlFeature`, `IntlChecker`, `IntlLowerer` | `intl`, `intl_number`, `intl_text`, `intl_names`, `icu` | | `sema_intl.cpp`, `codegen_intl.cpp` |
| `bytes` | `BytesFeature`, `TypedArrayChecker`, `BufferChecker`, `ByteProofs`, `BytesLowerer` | `bytes`, `buffer`, `encodings`, `cjk` | | `sema_bytes.cpp` (1970), `codegen_bytes.cpp` |
| `process` | `ProcessFeature`, `ProcessChecker`, `ProcessLowerer` | `process` | | `sema_process.cpp`, `codegen_process.cpp` |
| `fs` | `FsFeature`, `FsDeclarer` (`Stats`, `Dirent`, `SystemError`), `FsChecker`, `FsPromisesChecker`, `ReadlineChecker`, `FsLowerer` | `fs` (4390 → `fs_sync`, `fs_async`, `fs_errors`, `stdin`) | | `sema_node.cpp` (часть), `sema_async_io.cpp`, `codegen_node.cpp`, `codegen_async_io.cpp` |
| `path` | `PathFeature`, `PathChecker`, `PathLowerer`, `path_exports` | `path` | | `sema_node.cpp` (часть) |
| `os` | `OsFeature`, `OsChecker`, `OsLowerer`, `os_exports` | `os` | | `sema_node.cpp` (часть) |
| `child_process` | `ChildProcessFeature`, `ChildChecker`, `ChildLowerer` | `child` | | `sema_child.cpp`, `codegen_child.cpp` |
| `events` | `EventsFeature`, `EventMapInference`, `EmitterChecker`, `EventTargetChecker`, `EventsLowerer` | | `events.tz`, `web.tz` | `sema_events.cpp` (1362), `codegen_events.cpp` |
| `stream` | `StreamFeature`, `StreamChecker`, `ChunkTypes`, `StreamLowerer` | `stream` | `stream.tz` (3989 → `readable`, `writable`, `duplex`, `pipeline`), `stream_consumers.tz`, `stream_promises.tz`, `string_decoder.tz`, `fs_stream.tz` | `sema_stream.cpp` (1453), `codegen_stream.cpp` |
| `net` | `NetFeature` | `net`, `deadline` | | — |
| `http` | `HttpFeature`, `FetchChecker`, `ServeChecker` | `http`, `decompress` | `http.tz`, `fetch.tz`, `url.tz` | части `sema_library.cpp` |
| `tls` | `TlsFeature`, `TlsLinker` | `tls` (с `tls_roots.h`) | | — |
| `crypto` | `CryptoFeature`, `CryptoDeclarer`, `HashChecker`, `KeyChecker`, `CipherChecker`, `X509Checker`, `WebCryptoChecker`, `CryptoLowerer`, `CryptoLinker` | по модулю на `crypto*.c` | `webcrypto.tz` | `sema_crypto.cpp` (1689), `sema_webcrypto.cpp`, `codegen_crypto.cpp`, `crypto_api/` |

Сейчас `fs`, `path` и `os` — одна тема `node` (см. «Сейчас»): их C++ — общий `sema_node.cpp`. На
шаге 5 она расходится на три, и модули `runtime/library/node/fs/`, `path/`, `os/` уходят в свои темы.

В ядре остаётся то, у чего свой синтаксис или что есть у любого значения: числа, строки, массивы
и их методы, объекты, `Record` / `Map` / `Set`, классы и декораторы, generics, исключения,
генераторы, async, `Promise` и таймеры.

## Рантайм: `runtime/core/` и `runtime/library/`

Рантайм на C — модули, а не классы; правило то же: модуль (`.c` и его `.h`) — в своей папке, таблицы
и их генераторы (`unicode_tables.h`, `gen_unicode_tables.mjs`) — в папке модуля, которому нужны.
Это уже сделано; осталось разрезать два больших файла:

```
runtime/core/
  tzrt/             tzrt.h — только общее: TZ_HOT, дескрипторы типов, раскладки
                    (← tzrt.h, 1784 строки → по заголовку на модуль)
  output/           вывод в stdout и stderr, граница стека, сбой (← output.c)
  alloc/ group/ publish/                       память
  string/ unicode/ number/ array/ object/ map/ closure/ unknown/   значения и таблицы к ним
  error/                                       исключение в полёте, стек
  async/ io/ parallel/                         цикл событий, IOCP, потоки
  pendulum/                                    Pendulum: вывод тактами
```

**Pendulum** (`core/pendulum/`) — вывод тактами. Объект, которому есть что отправить (соединение
HTTP/2), кладёт в список своего потока «гирю» (`TzWeight`, `tz_pendulum_hold`) вместо системного
вызова; взмах (`tz_pendulum_swing`) отпускает все гири потока разом — одна отправка на соединение
вместо отправки на каждый `respond` / `write` / `end`. Взмах — в конце куска (`run_job`), после
завершения ввода-вывода в пуле, перед ожиданием очереди и кусков (`tz_order_wait`, `finish_job`,
`grant_turn`) и до и после ожидания главного цикла (`tz_io_poll`); главный цикл не кончается, пока
гири есть. Правило: **поток засыпает только после взмаха**. Что отправлять — у владельца гири
(`NetConn::weight`, `net_hold` в `library/net/net/`). Взмах не запускает код программы под замком
соединения: `Promise`, выполненные во время взмаха (`drain` записи, конец потока), откладываются
(`tz_trigger_hold`, список растёт) и запускаются после — в куске, на главном или передаются
главному. В раннем куске взмах — внутри цикла его местной очереди (`run_early`): реакторы, которые
взмах туда добавил, выполняются в том же куске. Тест — `run/http2_pendulum`.

**Сторож** (`watchdog` в `pendulum.c`) — чтобы гиря не ждала потока, который долго считает без
`await`. Гири потока лежат в его `Slot` под маленьким замком, рядом — время первой гири (`since`).
Поток при первой гире ставит свой бит в общей маске (`tz_pendulum_marks`) и, если сторож спит,
будит его; на взмахе маску не трогает. Сторож — отдельный поток с высшим приоритетом: пока маска
пуста, спит; иначе смотрит только отмеченные потоки и спит до ближайшего срока (`since` + 1 мс,
таймер высокого разрешения). Гири старше срока забирает и отпускает сам, `Promise` отдаёт главному
(`tz_ahead_forward`). Бит потока без гирь снимает сторож: снял — перечитал `since` и, если гиря
успела появиться, ставит бит снова. Так готовый ответ уходит через ~2 мс, а не после чужого
расчёта; без гирь сторож не просыпается. Счётчики — при `TZ_PARALLEL_STATS`. Тест —
`run/http2_slow_neighbor`.

**Сторож раздаёт куски** (1.11). Продолжения, которые библиотека пометила `aheadMovable` (цикл
потоков HTTP/2 и начало каждого потока в `http.tz` и `http2.tz`), встают не в обычную местную
очередь потока, а в свою, под замком (`movable_head` в `TzThread`). Перед каждым следующим куском
поток отмечает, какие из них уже стояли в очереди (`movable_ready`), и кладёт гирю
`movable_weight`. Свой взмах эту гирю просто снимает. Если же её забирает сторож (поток считает
дольше 1 мс), отмеченные куски уходят в пул отдельными ранними задачами (`hand_out`). Переносить
можно только помеченное и только вставшее в очередь до текущего куска. Обычные продолжения могут
делить с текущим куском объекты без атомарного счётчика (например, `Promise` вызова async-функции
у вызывающего и вызываемого), и в двух потоках сразу их трогать нельзя. Флаг переносимости —
бит 18 в номере места `await` (`MOVABLE`, `site_number`). Тест — `run/http2_fast_after_slow`.

**Провокатор гонок** (`TZ_PARALLEL_PROVOKE`, 1.11) — для тестов. Рантайм спит 1 мс
(`tz_provoke_pause` в `parallel.c`) в окнах, где другой поток может застать группу объектов
посреди перемены: перед освобождением общей группы, на которую есть слабые ссылки (`provoke(1)` в
`group.c`, значение `free`), и в слиянии групп сразу после обмена старшего (`provoke(2)`,
значение `merge`); `1` — оба окна. Гонка, которая без него случается раз в сотни запусков, с ним
видна почти в каждом. Тест — `run/group_race` (провокатор включён в его шапке).

## Пакеты: `compiler/packages/`

Файлы уже по папкам (`project/`, `fetch/`, `net/`…); дальше — по классу на папку:

```
packages/
  manifest/        Manifest: package.json (← project.cpp, 1111)
  lock/            Lock: package-lock.json
  package_graph/   PackageGraph: подготовка пакетов к сборке (← preparePackages)
  semver/          Semver, VersionRange
  jsr_client/      JsrClient (← fetch.cpp)
  git_client/      GitClient (← fetch.cpp)
  http_client/     HttpClient: WinHTTP (← net.cpp)
  json_reader/     JsonReader (← packages/json/json.cpp)
  scanner/         Scanner: файлы пакета по импортам (← scan.cpp)
  port/
    porter/        Porter: tz port целиком (← port.cpp, 1388)
    rewriter/      Rewriter: автоматические замены
    port_notes/    PortNotes: что править руками
```

## Команды: `compiler/cli/` ← `cli/driver/driver.cpp`, `packages/commands/`

```
cli/
  main.cpp
  args/              Args: разбор командной строки (← parseArgs, usage)
  build_command/ run_command/ explain_command/ init_command/ add_command/
  remove_command/ update_command/ port_command/ licenses_command/ version_command/
  error_printer/     ErrorPrinter: печать Errors с местами
```

Команда — класс с `run(Args)`. `main` выбирает команду по первому слову.

## Сборка

Так уже собирается:

- [compiler/CMakeLists.txt](../compiler/CMakeLists.txt) собирает `tz.exe` из всех `.cpp` под
  `compiler/` по маске, без списка файлов; `#include` — от корня репозитория.
- [runtime/CMakeLists.txt](../runtime/CMakeLists.txt) — `tzrt.lib`, `tzrt_mt.lib`, `tzrt.bc` и
  `tzrt_mt.bc` из всех `.c` под `runtime/core/` и `runtime/library/`, кроме `crypto/` и `tls/`: те
  идут в `tzcrypto.lib`, по объекту на часть.
- [library/CMakeLists.txt](../library/CMakeLists.txt) копирует `library/*/*.tz` в `bin/lib` рядом
  друг с другом: загрузчик ищет их там по имени файла, как раньше.
- Тесты не меняются: `tests/run`, `tests/errors`, `tests/cli` проверяют поведение, а не устройство.

## Как переезжать

Шагами. После каждого шага все тесты проходят, и ты коммитишь.

0. **Три дерева** — сделано 25 октября. `src/` и корневой `runtime/` разложены по `compiler/`,
   `runtime/core/`, `runtime/library/` и `library/`, по папке на класс или модуль; логика та же.
1. **Основа** — сделано: `.clang-format` в корне (код отформатирован им), `Result`, `ok`, `err`,
   `Errors`, `Diagnostic`, `pipeline.cpp`.
2. **`cli` и `packages`** — сделано: по классу в папку (кроме `FilePort`, см. «Сейчас»).
3. **`load`** — сделано: загрузчик, лексер и парсер — классы из списка, текст литералов отдельно.
4. **Каркас тем** — сделано: `Feature`, `FeatureRegistry`; `call.feature` и `call.op` — нет, см.
   «Сейчас».
5. **Остальные темы** — сделано: части `Sema` и `CodeGen` ушли в классы тем, их ветки — в крючки;
   `node` разошёлся на `fs`, `path` и `os` во всех деревьях.
6. **`overflow`, `parallel`, `memory`** — сделано: классы; анализ памяти — свой проход
   `MemoryPass` с `MemoryPlan`.
7. **`Sema` → `declare`, `infer`, `check`, `instances`, `whole_program`** — сделано: пять
   проходов и классы по папкам; `Sema` стал `Checker`.
8. **`CodeGen` → `lower`** — сделано: классы по папкам; `CodeGen` стал `Lowering`.
9. **Уборка** — сделано: `sema.h` и `codegen.h` ушли, пустых папок нет, `tzrt.h` и большие файлы
   рантайма разрезаны; `enum Builtin` остался (см. «Сейчас»).

## Решённые вопросы

1. **Комментарии** — их нет, см. «Правила кода».
2. **Остановка после каждого прохода** — нет: ошибки проходов копятся, см. «Правила кода».
3. **Тема из одного класса** — таких тем нет. У `os` и `path` был один класс, потому что остальное
   лежало в чужой теме `builtin_modules`; теперь у каждой своя `Feature`, проверка, IR и список
   экспортов, а модули `node:*` подключаются крючками `exportProblem`, `checkModuleCall`,
   `checkModuleValue` и `checkModuleMember`. Правило «класс — в своей папке» остаётся без
   исключений.
