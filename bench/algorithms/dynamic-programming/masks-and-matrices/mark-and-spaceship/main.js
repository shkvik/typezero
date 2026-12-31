import { readInts } from "../../../shared/shared.js";

const kSmall = 7;
const box = readInts();

function limitOf(moves) {
  return Math.trunc((moves * (moves + 1)) / 2);
}

function encode(point) {
  const sizes = point.map((value) => Math.abs(value)).sort((a, b) => a - b);

  return sizes.reduce((code, size) => code * 8192 + size, 0);
}

function decode(code) {
  return [
    Math.floor(code / 2 ** 39) & 8191,
    Math.floor(code / 2 ** 26) & 8191,
    Math.floor(code / 2 ** 13) & 8191,
    code & 8191,
  ];
}

function sumOf(code) {
  return decode(code).reduce((sum, size) => sum + size, 0);
}

function moved(point, place, step) {
  return encode(
    point.map((size, index) => (index === place ? size + step : size)),
  );
}

function isBad(code, moves, before) {
  const point = decode(code);
  const limit = limitOf(moves - 1);

  for (let place = 0; place < 4; place++) {
    for (const step of [moves, -moves]) {
      const other = moved(point, place, step);

      if (sumOf(other) <= limit && !before.has(other)) {
        return false;
      }
    }
  }

  return true;
}

function smallPoints(moves) {
  const limit = limitOf(moves);
  const codes = [];

  for (let a = 0; 4 * a <= limit; a++) {
    for (let b = a; a + 3 * b <= limit; b++) {
      for (let c = b; a + b + 2 * c <= limit; c++) {
        for (let d = c; a + b + c + d <= limit; d++) {
          if ((a + b + c + d) % 2 === limit % 2) {
            codes.push(encode([a, b, c, d]));
          }
        }
      }
    }
  }

  return codes;
}

function grown(before, moves) {
  const limit = limitOf(moves);
  const codes = new Set();

  for (const code of before) {
    const point = decode(code);

    for (let place = 0; place < 4; place++) {
      for (const step of [moves, -moves]) {
        const other = moved(point, place, step);

        if (sumOf(other) <= limit) {
          codes.add(other);
        }
      }
    }
  }

  return codes;
}

function images(code) {
  const point = decode(code);
  const seen = new Set();

  for (let order = 0; order < 256; order++) {
    const places = [
      order & 3,
      Math.floor(order / 2 ** 2) & 3,
      Math.floor(order / 2 ** 4) & 3,
      Math.floor(order / 2 ** 6),
    ];

    if (new Set(places).size < 4) {
      continue;
    }

    const turned = places.map((place) => point[place] ?? 0);

    if (turned.every((size, index) => size <= (box[index] ?? 0))) {
      seen.add(turned.reduce((sum, size) => sum * 8192 + size, 0));
    }
  }

  return seen.size * 2 ** point.filter((size) => size > 0).length;
}

function firstMoves(sum, from) {
  let moves = from;

  while (limitOf(moves) < sum || limitOf(moves) % 2 !== sum % 2) {
    moves++;
  }

  return moves;
}

function countsBySum() {
  let counts = [1];

  for (const side of box) {
    const next = new Array(counts.length + side).fill(0);

    for (const [sum, count] of counts.entries()) {
      for (let size = 0; size <= side; size++) {
        if (sum + size >= 0 && sum + size < next.length) {
          next[sum + size] += size === 0 ? count : 2 * count;
        }
      }
    }

    counts = next;
  }

  return counts;
}

function badSets(most) {
  const sets = [new Set()];

  for (let moves = 1; moves <= most; moves++) {
    const before = sets[moves - 1] ?? new Set();
    const codes =
      moves <= kSmall ? smallPoints(moves) : [...grown(before, moves)];

    const bad = codes.filter((code) => isBad(code, moves, before));

    sets.push(new Set(bad));
  }

  return sets;
}

function total() {
  const most = box.reduce((sum, side) => sum + side, 0);
  let result = 0;

  for (const [sum, count] of countsBySum().entries()) {
    result += count * firstMoves(sum, 0);
  }

  const sets = badSets(firstMoves(most, 0) + 12);

  for (const [moves, codes] of sets.entries()) {
    for (const code of codes) {
      const sum = sumOf(code);

      if (sum > most || firstMoves(sum, 0) !== moves) {
        continue;
      }

      const count = images(code);

      if (count === 0) {
        continue;
      }

      let real = moves;

      while (sets[real]?.has(code) ?? false) {
        real = firstMoves(sum, real + 1);
      }

      result += count * (real - moves);
    }
  }

  return result;
}

console.log(total());
