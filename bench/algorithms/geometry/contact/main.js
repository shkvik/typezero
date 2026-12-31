import { readInts } from "../../shared/shared.js";

const kNear = 0.0000001;
const kNowhere = { x: 0.0, y: 0.0 };

function corner(points, index) {
  const { x, y } = points[index] ?? kNowhere;

  return { x, y };
}

function squared(a, b) {
  return (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
}

function isSame(a, b) {
  return Math.abs(a - b) < kNear;
}

class Move {
  constructor(start, end, goal, goalEnd, turn) {
    this.turn = turn;

    this.start = { x: start.x, y: start.y };
    this.goal = { x: goal.x, y: goal.y };
    this.sideX = end.x - start.x;
    this.sideY = end.y - start.y;
    this.newX = goalEnd.x - goal.x;
    this.newY = goalEnd.y - goal.y;
  }

  of(point) {
    const x = point.x - this.start.x;
    const y = point.y - this.start.y;
    const length = this.sideX * this.sideX + this.sideY * this.sideY;
    const along = (x * this.sideX + y * this.sideY) / length;
    const aside = (this.turn * (y * this.sideX - x * this.sideY)) / length;

    return {
      x: this.goal.x + along * this.newX - aside * this.newY,
      y: this.goal.y + along * this.newY + aside * this.newX,
    };
  }
}

function joined(points, extra) {
  const result = points.map((point) => ({ x: point.x, y: point.y }));

  for (const { x, y } of extra) {
    if (!result.some((point) => squared(point, { x, y }) < kNear)) {
      result.push({ x, y });
    }
  }

  return result;
}

function attached(points, body) {
  const found = [];

  for (const from of points) {
    for (const to of points) {
      const length = squared(from, to);

      for (const [index, start] of body.entries()) {
        for (const end of body.slice(index + 1)) {
          if (length < kNear || !isSame(length, squared(start, end))) {
            continue;
          }

          for (const turn of [1.0, -1.0]) {
            const move = new Move(start, end, from, to, turn);

            found.push(
              joined(
                points,
                body.map((point) => move.of(point)),
              ),
            );
          }
        }
      }
    }
  }

  return found;
}

function smallest(bodies, other) {
  return bodies.reduce((least, body) => Math.min(least, body.length), other);
}

function rigid(points, first, second) {
  return attached(points, first).reduce(
    (least, body) => Math.min(least, smallest(attached(body, second), 9)),
    9,
  );
}

function rigidAll(points, a, b, c) {
  return attached(points, a).reduce(
    (least, body) => Math.min(least, rigid(body, b, c), rigid(body, c, b)),
    9,
  );
}

function distances(points) {
  return points.flatMap((from, index) =>
    points.slice(index + 1).map((to) => squared(from, to)),
  );
}

function closes(sides) {
  const lengths = sides.map((side) => Math.sqrt(side));
  const sum = lengths.reduce((total, length) => total + length, 0.0);

  return lengths.every((length) => 2.0 * length <= sum + kNear);
}

function canClose(a, b, c) {
  return distances(a).some((one) =>
    distances(b).some((other) =>
      distances(c).some((last) => closes([one, other, last])),
    ),
  );
}

function canCloseAll(a, b, c, d) {
  return distances(a).some((one) =>
    distances(b).some((two) =>
      distances(c).some((three) =>
        distances(d).some((four) => closes([one, two, three, four])),
      ),
    ),
  );
}

function bestOfThree(a, b, c) {
  return Math.min(
    canClose(a, b, c) ? 6 : 7,
    smallest(attached(a, b), 5) + 2,
    smallest(attached(b, c), 5) + 2,
    smallest(attached(a, c), 5) + 2,
    rigid(a, b, c),
    rigid(a, c, b),
    rigid(b, c, a),
  );
}

function twoBodies(a, b, c, d) {
  const others = attached(c, d);
  let best = 9;

  for (const body of attached(a, b)) {
    if (canClose(body, c, d)) {
      best = Math.min(best, body.length + 3);
    }

    for (const other of others) {
      best = Math.min(
        best,
        body.length + other.length - 1,
        smallest(attached(body, other), 9),
      );
    }
  }

  return best;
}

function placed(ship, side, goal, end) {
  const start = corner(ship, side);
  const next = corner(ship, (side + 1) % 3);
  const top = corner(ship, (side + 2) % 3);

  return [
    [new Move(start, next, goal, end, 1.0).of(top)],
    [new Move(start, next, end, goal, 1.0).of(top)],
    [new Move(start, next, goal, end, -1.0).of(top)],
    [new Move(start, next, end, goal, -1.0).of(top)],
  ];
}

function sideOf(ship, side) {
  return squared(corner(ship, side), corner(ship, (side + 1) % 3));
}

function ring(first, second, third, last) {
  let best = 9;

  for (let code = 0; code < 27; code++) {
    const a = sideOf(first, code % 3);
    const b = sideOf(second, Math.trunc(code / 3) % 3);
    const c = sideOf(third, Math.trunc(code / 9));

    if (!closes([a, b, c])) {
      continue;
    }

    const width = Math.sqrt(a);
    const x = (a + c - b) / (2.0 * width);
    const p = { x: 0.0, y: 0.0 };
    const q = { x: width, y: 0.0 };
    const r = { x, y: Math.sqrt(Math.max(0.0, c - x * x)) };

    for (const top of placed(first, code % 3, p, q)) {
      for (const right of placed(second, Math.trunc(code / 3) % 3, q, r)) {
        for (const left of placed(third, Math.trunc(code / 9), r, p)) {
          const corners = joined([p, q, r], [...top, ...right, ...left]);

          best = Math.min(best, smallest(attached(corners, last), 9));
        }
      }
    }
  }

  return best;
}

function columns(a, b, c, d) {
  return Math.min(
    canCloseAll(a, b, c, d) ? 8 : 9,
    bestOfThree(a, b, c) + 2,
    bestOfThree(a, b, d) + 2,
    bestOfThree(a, c, d) + 2,
    bestOfThree(b, c, d) + 2,
    rigidAll(a, b, c, d),
    rigidAll(a, c, b, d),
    rigidAll(a, d, b, c),
    rigidAll(b, c, a, d),
    rigidAll(b, d, a, c),
    rigidAll(c, d, a, b),
    twoBodies(a, b, c, d),
    twoBodies(a, c, b, d),
    twoBodies(a, d, b, c),
    twoBodies(b, c, a, d),
    twoBodies(b, d, a, c),
    twoBodies(c, d, a, b),
    ring(a, b, c, d),
    ring(a, b, d, c),
    ring(a, c, d, b),
    ring(b, c, d, a),
  );
}

function readShip() {
  const numbers = readInts();

  return [0, 2, 4].map((place) => ({
    x: numbers[place],
    y: numbers[place + 1],
  }));
}

const ships = [readShip(), readShip(), readShip(), readShip()];
const [a = [], b = [], c = [], d = []] = ships;

console.log(columns(a, b, c, d));
