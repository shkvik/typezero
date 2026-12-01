"""The declarations the moves of the group `values` use.

kHead is given to the compiler and to node. kNative is given to the compiler only, and
kPlain is the same as node is given it: node has no `Result`, and it gives what
`JSON.parse` reads as it is.
"""

kHead = """class Point {
  public readonly x: int;
  public readonly y: int;

  public constructor(x: int, y: int) {
    this.x = x;
    this.y = y;
  }
}

function spot(point: Point): int {
  return point.x + point.y;
}

function sameOne(item: Lent<Doc>): Read<Doc> {
  return item;
}

function seen(item: Read<Doc>): int {
  return item.name.length + item.visits;
}

function kept(item: Own<Doc>): int {
  return item.name.length;
}

function stocked(): Map<string, Doc> {
  const found = new Map<string, Doc>();

  found.set("first", new Doc("first"));
  found.set("second", new Doc("second one"));

  return found;
}

function sameDict(items: Lent<Map<string, Doc>>): Read<Map<string, Doc>> {
  return items;
}

function sized(items: Read<Map<string, Doc>>): int {
  let total = 0;

  for (const [key, item] of items) {
    total += key.length + item.name.length;
  }

  return total;
}

function emptied(items: Own<Map<string, Doc>>): int {
  return items.size;
}

function light(item: Read<Doc> | undefined): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

function named(): Set<string> {
  const found = new Set<string>();

  found.add("first");
  found.add("second one");

  return found;
}

function sameSet(items: Lent<Set<string>>): Read<Set<string>> {
  return items;
}

function wide(items: Read<Set<string>>): int {
  let total = 0;

  for (const item of items) {
    total += item.length;
  }

  return total + items.size;
}

function used(items: Own<Set<string>>): int {
  return items.size;
}

function paired(): [Doc, Doc] {
  return [new Doc("left"), new Doc("right one")];
}

function samePair(items: Lent<[Doc, Doc]>): Read<[Doc, Doc]> {
  return items;
}

function paid(items: Read<[Doc, Doc]>): int {
  return items[0].name.length + items[1].name.length;
}

function split(items: Own<[Doc, Doc]>): int {
  return items[0].name.length;
}

interface Noted {
  name: string;
  items: Doc[];
}

function sameRecord(value: Lent<Noted>): Read<Noted> {
  return value;
}

function told(value: Read<Noted>): int {
  return value.name.length + count(value.items);
}

function closed(value: Own<Noted>): int {
  return value.items.length;
}

function some(): Doc[] | undefined {
  return made();
}

function sameMaybe(items: Lent<Doc[] | undefined>): Read<Doc[] | undefined> {
  return items;
}

function tally(items: Read<Doc[] | undefined>): int {
  if (items == undefined) {
    return 1;
  }

  return count(items);
}

function drained(items: Own<Doc[] | undefined>): int {
  if (items == undefined) {
    return 2;
  }

  return items.length;
}

interface Fail {
  kind: "INVALID";
  code: "ERR_NONE";
  message: string;
}

function tried(flag: boolean): Result<Doc[], Fail> {
  if (flag) {
    return ok(made());
  }

  return err({ kind: "INVALID", code: "ERR_NONE", message: "none" });
}

function sameResult(found: Lent<Result<Doc[], Fail>>): Read<Result<Doc[], Fail>> {
  return found;
}

function passed(found: Read<Result<Doc[], Fail>>): int {
  if (found.isOk()) {
    return count(found.value);
  }

  return found.error.message.length;
}

function opened(found: Own<Result<Doc[], Fail>>): int {
  if (found.isErr()) {
    return 0;
  }

  return found.value.length;
}

function sameJson(value: Lent<Json>): Read<Json> {
  return value;
}

function depth(value: Read<Json>): int {
  if (Array.isArray(value)) {
    return value.length;
  }
  if (typeof value == "string") {
    return value.length;
  }

  return 1;
}

function spent(value: Own<Json>): int {
  return depth(value);
}

function counter(): () => int {
  const items = made();

  return (): int => count(items);
}

function spun(job: Own<() => int>): int {
  return job();
}

class Shape {
  public readonly side: int;

  public constructor(side: int) {
    this.side = side;
  }
}

class Circle extends Shape {
  public constructor() {
    super(1);
  }
}

function widened(shapes: Mut<Shape[]>): int {
  shapes.push(new Shape(4));

  return shapes.length;
}

function owned(shapes: Own<Shape[]>): int {
  return shapes.length;
}

type Target = {
  readonly module: int;
  readonly item: int;
};

function drawn(target: Target): int {
  return target.module + target.item;
}

class Handle {
  public job: () => int;

  public constructor() {
    this.job = (): int => 1;
  }
}

"""

kNative = """function parsed(): Json {
  const found = JSON.parse("{\\"name\\": \\"one\\", \\"items\\": [1, 2, 3]}");
  if (found.isErr()) {
    return 0;
  }

  return found.value;
}

"""

kPlain = """function ok(value) {
  return {
    value,
    isOk: () => true,
    isErr: () => false,
    unwrapOr: (other) => value,
  };
}

function err(error) {
  return {
    error,
    isOk: () => false,
    isErr: () => true,
    unwrapOr: (other) => other,
  };
}

function parsed() {
  return JSON.parse("{\\"name\\": \\"one\\", \\"items\\": [1, 2, 3]}");
}

"""
