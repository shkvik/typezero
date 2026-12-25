# Модули

Решения, принятые 23 октября 2026 года. Шаги 1–3 плана сделаны 24 октября (`embedBytes` — вместе с
байтами), шаг 4 — 25 октября. 25 октября решено, что файлы tz называются `.tz` (раздел 2);
26 октября — что разбор JSON отдаёт `Result` ([errors.md](errors.md)), а числа из `Json`
переводят явными методами ([numbers.md](numbers.md)); подробности — в конце, в разделе «План
реализации».

## Коротко

- Файлы программ на tz — `.tz`: `main.tz`, `math.tz`. Файлы `.ts` и `.js` tz не собирает.
- Импорт — одной формой: `import { a, b as c } from "./x"`. Импорта по умолчанию,
  `export default`, `import * as`, `import "./x"` и слова `type` в импорте нет. Исключения —
  файл JSON (с 29 октября, раздел 5): `import config from "./config.json" with { type: "json" }`,
  и список частей класса (с 15 ноября): `import "./expressions.tz"` в файле класса, у которого
  в `expressions.tz` есть `partial class` ([objects.md](objects.md), раздел 6).
- Экспорт: `export` перед объявлением, `export { a, b as c }`, `export { a } from "./x"`,
  `export * from "./x"`.
- `as` есть только в `import` и `export` — как переименование. Оператора `as` нет.
- Циклические импорты разрешены. Ошибка компиляции — только если модуль при загрузке читает
  ещё не заданную переменную другого модуля (в node это `ReferenceError` при запуске).
- Пакеты — по имени (`import { z } from "zod"`), из JSR и git: [packages.md](packages.md).
- Файлы данных вшиваются в exe: `embedText(путь)`, JSON — `import config from "./config.json"
  with { type: "json" }` (точный тип) или `JSON.parse(embedText(путь))` (тип `Json`); оба
  проверяются при сборке. У JSON свой тип `Json`; `null` бывает только в нём.

## 1. Импорт и экспорт

```ts
// math.tz
export const PI = 3.14159
export function add(a: number, b: number) { return a + b }
function helper() { ... }              // без export — видно только внутри math.tz

// geometry/index.tz — «витрина» каталога
export { area } from "./circle"        // реэкспорт по имени
export * from "./square"               // реэкспорт всего, что экспортирует square.tz

// main.tz
import { add, PI } from "./math"
import { add as plus } from "./math"   // переименование
import { area, Circle } from "./geometry"   // типы импортируются так же, как значения
```

- **Импортированное только читают**, но изменения видны, как в JS:
  `import { counter, increment } from "./state"` — после `increment()` `counter` уже другой;
  `counter = 5` — ошибка.
- **`as`** — только переименование в фигурных скобках `import` и `export`
  (`import { add as plus }`, `export { area as circleArea }`). Это не приведение типа:
  оператора `as` в языке нет.
- **`export *`**: если два файла под звёздочками экспортируют одно имя — ошибка компиляции, как
  в tsc.
- **Ошибки с подсказкой** на остальные формы:
  - `import square from "./math"` и `export default` → экспортировать и импортировать по
    имени;
  - `import * as geo from "./geometry"` → перечислить нужные имена;
  - `import "./x"` (ради побочных действий) → импортировать то, что нужно, по имени. Так
    можно писать только про файл, где лежит часть класса этого файла (`partial class`):
    импорт перечисляет части класса;
  - `import type { T }` и `import { type T }` → писать без `type`.
- **`namespace` из TS** (`namespace Foo { ... }`) нет — это старая замена модулям; ошибка с
  подсказкой вынести в отдельный файл. `declare module`, `declare global`, `/// <reference>`,
  `require` и динамического `import()` тоже нет; `require` — ошибка с подсказкой про `import`
  (решено 19 ноября).

## 2. Файлы и пути

- **Файлы tz — `.tz`** (решено 25 октября). Синтаксис тот же, что у TypeScript, но язык свой.
  Скрипт на TS становится программой на tz, когда его переименовывают в `.tz` и правят то, что
  tz не принимает; библиотеку на TS переносит `tz port` ([packages.md](packages.md)). Пакеты для
  tz — тоже файлы `.tz`.
- `"./math"` и `"./math.tz"` — это `math.tz`.
- `"./math.ts"`, `"./math.js"` (так пишут в TS для node) и другие расширения TS и JS — ошибка с
  подсказкой: `the files of tz end in .tz: import './math' or './math.tz'`. Если рядом лежит
  `math.ts`, подсказка предлагает переименовать его; то же у `"./math"`, когда есть только
  `math.ts`. `tz build main.ts` — ошибка `rename it to main.tz`.
- Каталог — его `index.tz`: `"./geometry"` → `geometry/index.tz`.
- Пути только относительные (`./`, `../`). Имя без точки (`"zod"`) — пакет
  ([packages.md](packages.md)); `node:fs`, `tz:io` — встроенная библиотека ([io.md](io.md)).

## 3. Сборка и порядок загрузки

- `tz build main.tz` сам находит все файлы по импортам; на выходе — один exe. Экспорты, которые
  никто не использует, в exe не попадают.
- Порядок загрузки — как в JS: сначала то, что модуль импортирует (по порядку импортов), потом
  он сам; каждый модуль — один раз. Код верхнего уровня выполняется при загрузке модуля.
- Классы, функции и типы готовы ещё при компиляции, поэтому от порядка загрузки не зависят: в
  отличие от node, `class Circle extends Shape` работает при любом порядке импортов.

## 4. Циклические импорты

Цикл (`a.tz` импортирует `b.tz`, `b.tz` — `a.tz`, прямо или через другие файлы) разрешён: так
пишут типы, которые ссылаются друг на друга, взаимно рекурсивные функции в разных файлах,
модели данных с отношениями.

Ошибка — только если код, который выполняется при загрузке модуля (не внутри функции), читает
переменную другого модуля, которая к этому моменту ещё не задана, — прямо или через вызванную
функцию. Пример: `main.tz` импортирует `a.tz`, `a.tz` первой строкой импортирует `b.tz`, значит,
`b.tz` выполняется целиком раньше `a.tz`:

```ts
// b.tz
import { aName, getA } from "./a"
export const bSeesA = "b видит " + aName   // ошибка
export const bCallsA = getA()              // ошибка: getA читает aName
export function bLater() { return aName }  // ок: при вызове всё уже загружено
```

```
b.tz читает aName из a.tz при загрузке, но a.tz в этот момент ещё не загружен:
main.tz → a.tz → b.tz → (a.tz уже начат). Вычисли это внутри функции или перенеси aName
туда, где нет цикла.
```

Какой из файлов окажется «виноват», зависит от порядка импортов: если в `main.tz` поменять их
местами, ошибка переедет в `a.tz`. Поэтому сообщение показывает всю цепочку. Внутри одного
файла такая проверка уже есть: вызов функции с верхнего уровня раньше, чем объявлена глобальная
переменная, которую она читает, — ошибка.

## 5. Файлы данных и JSON

**Импорт файла JSON** (решено и сделано 29 октября):

```ts
import config from "./config.json" with { type: "json" }
// config.json: { "port": 8080, "host": "localhost", "proxy": null, "tags": ["web", null] }
// тип:         { port: int; host: string; proxy: Json; tags: Json[] }
console.log(config.port + 1)                    // 8081, без проверок
```

- Файл вшивается при сборке: его значение — литерал программы, будто его вставили в код руками.
  При запуске ничего не читается и не разбирается; поменял файл — пересобери. Значение одно на
  программу: все импорты одного файла — один объект.
- `with { type: "json" }` обязателен, как в node и TS (стандарт ES2025). Только целиком:
  `import { port } from "./config.json"` — ошибка (файл JSON — одно значение).
- Тип точный: число без точки и без `e` — `int`, с ними — `double`; `[1, 2.5]` — `double[]`;
  объекты в массиве с разными полями — один тип, поле, которого нет у части объектов, —
  необязательное (`[{"name":"a","port":1},{"name":"b"}]` → `{ name: string; port?: int }[]`).
  Всё, что не сводится к одному типу, — `Json`: `null`, `["a", 1]`, пустой `[]` (`Json[]`).
- Свой тип — присваиванием, компилятор сверит при сборке: `const settings: Config = config`.
- Кривой JSON — ошибка сборки с местом в файле JSON. Повторяющийся ключ — берётся последний,
  как в JS. BOM в начале файла пропускается, как в node.
- Внутри: файл JSON становится модулем `export const json: <тип> = <литерал>`
  (`compiler/load/json_module`), импорт — `import { json as config }`.

**Вшить текст в exe:**

```ts
const config = JSON.parse(embedText("./config.json"))   // Json; синтаксис проверяется при компиляции
const page = embedText("./page.html")       // string
```

Путь — только строка-константа, относительно файла с вызовом: файл читается при компиляции, а
не при запуске (как `//go:embed` в Go, `include_str!` в Rust). Exe не требует файлов рядом.
Двоичные файлы — `embedBytes` ([bytes.md](bytes.md)). Настройки, которые меняют без
пересборки, читаются при запуске — это ввод-вывод.

**Тип `Json`** — встроенный:

```ts
type Json = null | boolean | number | string | Json[] | { [key: string]: Json }
```

- `JSON.parse(text)` возвращает `Result<Json, JsonError>` (в TS — `any`, а `any` у нас нет).
  Синтаксическая ошибка — `Err` с местом в тексте.
- Число длиннее 15 цифр помнит свой текст, и `JSON.stringify` пишет его без изменений
  (`9007199254740993` не становится `…992`, как в node). `typeof` и арифметика видят `double`.
- Числа в `Json` — `double` (JSON не различает целые и дробные; `typeof` у них — `"double"`);
  в `int` переводят явно: `Math.trunc(port).toInt()` с доказательством, что влезает
  ([numbers.md](numbers.md)), — или сразу `JSON.parse<Config>` с полем `port: int`: тогда
  целое и диапазон проверяет сгенерированный разбор.
- **`null` бывает только в значениях `Json`.** `{"phone": null}` даёт `j["phone"] == null`,
  а отсутствующий ключ — `undefined`; с 5 ноября `== null` и `== undefined` у `Json` строгие:
  первое верно только для `null`, второе — только для отсутствующего ключа
  ([small.md](small.md), раздел 3). `JSON.stringify(j)` выдаёт исходный текст без потерь. Во
  всём остальном языке «ничего» одно — `undefined`: `let x: string | null` — ошибка с
  подсказкой. Сравнивать с `null` можно только `Json`. `typeof null` — `"null"`, а не
  `"object"`, как в JS ([small.md](small.md), раздел 7). `null`, попав в `unknown`, становится
  `undefined`.
- **Целое в `Json`** — число JSON, то есть `double`: точно только в пределах ±2⁵³, поэтому
  `const j: Json = n` требует доказательства |n| ≤ 2⁵³, как `n.toDouble()`
  ([numbers.md](numbers.md)); `Record<string, int>` в `Json` не переходит. Больше — текстом,
  `String(n)`.
- `JSON.stringify` своего объекта пропускает поля со значением `undefined`, как JS. Нужен
  `null` в выводе — собрать `Json` явно: `const patch: Json = { phone: null }`.
- **Перевод `Json` в свои типы пишет программа** (с 29 октября; раньше —
  компилятор, [narrowing.md](narrowing.md), раздел 3). Было: `JSON.parse<Config>(text)` или
  `fromJson<Config>(j)` проверяет каждое поле и строит объект; результат — `Result`, `Err` с
  путём до поля ([narrowing.md](narrowing.md), раздел 3). Руками тоже можно — проверками и
  сужением.

## 6. Редактор

Файлы `.tz` VS Code сам не знает. Расширение [editors/vscode](../editors/vscode/README.md)
добавляет язык `tz`: подсветку грамматикой TypeScript, которая есть в VS Code, комментарии,
скобки и отступы как у TS, значок файлов `.tz` (буквы «TZ», с 29 октября). Ставится копией в каталог расширений
(`editors\vscode\install.ps1`).

- **Форматирование** — Prettier в расширении ([third_party/prettier](../third_party/prettier/README.md)):
  синтаксис у tz тот же, что у TypeScript, и Prettier читает файл `.tz` как TypeScript. Его
  настройки по умолчанию: отступ 2 пробела, точки с запятой, двойные кавычки, строки до 80
  знаков; концы строк остаются, как в файле. Только по команде (Alt+Shift+F, Format Selection),
  не при сохранении. Тест `tests/cli/format.cmake` проверяет, что Prettier разбирает все файлы
  `.tz` репозитория, кроме `tests/errors`.
- **Проверок нет.** Проверки типов, подсказок и перехода к определению в редакторе нет —
  ошибки показывает `tz build`. Их даст свой языковой сервер или плагин tsserver, который
  отдаёт файлы `.tz` проверке TypeScript.
- **Для плагина всё готово** рядом с tz, в `types/`: настройки tsc для программ tz,
  `@types/node` (node 24) и `tz.d.ts` ([editors/types](../editors/types/tz.d.ts)) —
  то, что в tz есть без импорта: числа из [numbers.md](numbers.md) (`int`, `int8` … `uint64`,
  `double`, `Bit`, методы `toInt32()` и другие), `decimal` с методами, `Json`,
  `JSON.parse<T>`, `fromJson`, `embedJson`, `embedText`, `embedBytes`, `Result` (свой, без
  neverthrow), типы ошибок (`FetchError`, `DateError`, `QuestionError`…), `HttpStatus` и
  `isHttpStatus`, `Constructor`, `ConstructorArgs`, `MethodDescriptor`,
  `Reflect.defineMetadata` и `getMetadata`, `Timeout`, типы Web Crypto, — и модуль `"tz:io"`;
  `"tz:http"` — из его объявления `http.d.tz` (раздел 7). С `Result` объявлены `node:fs`, `node:fs/promises`, `node:child_process`,
  `JSON.parse`, `RegExp.parse`, `Date.parse`, `decimal(текст)` и web: `fetch`, чтение тел,
  `URL.parse`, чтение web-потоков. Где `@types/node` объявляет иначе (исключение, `null`,
  свойство вместо метода), объявление tz.d.ts его не поменяет — tz меняет его в своей копии
  `@types/node` ([patch.cmake](../editors/types/patch.cmake)): `fetch`, тела, `bodyUsed()`,
  статус `HttpStatus`, `URL.parse`, `read()` и `for await` web-потоков, `desiredSize()`. Пока
  без `Result` в объявлениях: `node:crypto` и `crypto.subtle`, `Reflect.apply` / `construct`,
  `once()` / `on()`, `question`, потоки node (`for await`,
  `pipeline`, `finished`), `TextDecoder` с `fatal`. Тест `tests/cli/types.cmake` проверяет
  объявления TypeScript'ом из VS Code на копиях программ с расширением `.ts`.
- **Настройки tsc.** Каждый файл — модуль (`moduleDetection: "force"`), импорты как в tz, DOM
  нет, `strict` без `noImplicitAny` (tz выводит типы параметров из вызовов), декораторы как в tz
  (`experimentalDecorators`). Где tz знает больше, объявление мягче: для tsc целые типы и
  `decimal` — `number`, значение метаданных — `any`, как в пакете reflect-metadata.
- **Замер** на 332 программах `tests/run`, пока они были `.ts` и tsc их проверял: с его
  настройками по умолчанию ошибки были в 302 программах, всего 3813; с настройками и
  объявлениями tz — в 69 программах, 299 ошибок. Остались места, где tsc строже tz: перегрузки с
  телом у каждого варианта ([overloads.md](overloads.md)), чтение полей `Json` без проверки,
  члены, добавленные подменой класса, вычитание дат.

## 7. Объявления `.d.tz`

Решено 28 октября. У модуля может быть объявление — файл с тем же именем и `.d.tz` рядом:
`box.tz` и `box.d.tz`. Объявление — открытая часть модуля, с описанием и примерами для
людей и редактора; код модуля — без комментариев.

```ts
// box.d.tz
/** A box with a number. */
export declare class Box {
  /** What is in the box. */
  public readonly value: int;

  public constructor(value: int);

  /** Twice the value. @example new Box(2).twice() // 4 */
  public twice(): int;
}

/** Makes a pair. */
export declare function make(a: int): Pair;

export type Pair = {
  a: int;
  b?: string;
};
```

- **В объявлении только то, что модуль экспортирует:** `export type` (и `interface`),
  `export declare function` и `export declare class` — подписи без тел, и `import` типов,
  которые они называют. Код, тела и значения — ошибка.
- **`enum` и константы — как в TypeScript** (решено 17 ноября): `export declare enum Kind { Small,
  Large = 5 }` — члены со значениями, `export declare const limit: int;` и `export declare let
  count: int;` — тип без значения. Пока это читает только разбор в self/ (TZ1708 — значение,
  TZ1709 — нет типа); компилятор на C++ на обоих даёт ошибку, так что модуль с экспортом `enum`
  или константы объявления пока иметь не может.
- **tz сверяет объявление с модулем** при каждой сборке, где модуль есть: каждое имя,
  которое модуль экспортирует, объявлено, и ничего сверх; у типа — тот же тип (разница
  показывается по полю), у функции и метода — те же параметры (обязательные и
  необязательные) и тот же результат; у класса — все открытые и защищённые члены, с тем же
  доступом, `static`, `readonly`, `?` и типом. Закрытое (`private`) в объявление не пишут.
  Доступ у каждого члена написан явно ([style.md](style.md), раздел 4). Конструктор, который
  берёт класс, не открытый модулем, можно не объявлять: программе его всё равно не позвать.
  Расхождение — ошибка в объявлении (или у экспорта модуля, которого в объявлении нет), как в
  тесте `tests/cli/declarations.cmake`.
- **Пока не сверяется:** обобщённое (у типа, функции, класса с параметрами типов сверяется
  только их число) и реэкспорт `export { … } from`.
- **Для редактора** объявления модулей библиотеки становятся `.d.ts` при сборке tz:
  `library/http/http.d.tz` — `types/node_modules/@types/tz/http.d.ts` с `declare module
  "tz:http"` ([declarations.cmake](../editors/types/declarations.cmake)); `tz.d.ts` ссылается на
  него, а своего описания `tz:http` в нём больше нет.

## План реализации

На каждом шаге: тесты (многофайловые — каталог с `main.tz` и ожидаемым выводом), ошибки в
`tests/errors`, обновление README.

1. **Несколько файлов** (сделано). Разбор `import` / `export`, поиск файлов и пути, видимость внутри
   модуля, уникальные имена в exe, порядок загрузки модулей, выброс неиспользуемых экспортов,
   реэкспорт и `export *` с проверкой конфликтов, `as` в фигурных скобках, ошибки с
   подсказками на остальные формы.
2. **Циклы** (сделано). Граф импортов и проверка чтения при загрузке через модули (расширить проверку,
   которая уже есть внутри одного файла), сообщение с цепочкой.
3. **Файлы данных** (сделано; `embedBytes` — с [bytes.md](bytes.md), шаг 2). `embedJson` / `embedText`, тип `Json` с `null`, печать `Json` как в node.
   `JSON.parse` и `JSON.stringify` — после исключений ([errors.md](errors.md), шаг 2): разбор
   бросает `SyntaxError`.
4. **Редактор** (сделано 25 октября). Файлы `.tz`: загрузчик, `tz init`, пакеты и `tz port`,
   ошибки с подсказкой на `.ts` и `.js`, все тесты и примеры. Расширение VS Code с подсветкой и
   форматированием Prettier'ом ([editors/vscode](../editors/vscode/README.md)). `tz.d.ts` и настройки tsc рядом с tz,
   `@types/node` и undici-types в [third_party/types](../third_party/types/README.md),
   тест `tests/cli/types.cmake` — для будущего плагина tsserver; его самого нет.
5. **Поправки 26 октября** ([errors.md](errors.md), шаги 1–2; [numbers.md](numbers.md)):
   `JSON.parse`, `JSON.parse<T>` и `fromJson` отдают `Result`; обновить `tz.d.ts` под числа и
   библиотеку на `Result`. Сделано 26 октября: `import` из `"neverthrow"` — ошибка с подсказкой
   «встроено», свой `Result` в `tz.d.ts`, объявления neverthrow убраны из `third_party/types`.
6. **Объявления `.d.tz`** (раздел 7; сделано 28 октября): разбор (`DeclarationParser`), загрузка
   рядом с модулем и с модулем библиотеки, сверка (`DeclarationChecker`), `http.d.tz` для
   `tz:http` и `.d.ts` из него для редактора. Дальше: обобщённое и реэкспорт; объявления
   остальной библиотеки и встроенного компилятора (`node:fs`, числа, `JSON`… — сейчас в
   `tz.d.ts`); мосты в рантайм — в модулях `tz:internal`.
