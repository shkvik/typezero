import { multiply, power, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [length, place, most] = readTriple();
const size = Math.max(0, most - 1);
const width = size + 1;

function inverse(value) {
  return power(((value % kModulo) + kModulo) % kModulo, kModulo - 2, kModulo);
}

const shares = [0];

for (let index = 1; index <= most + 1; index++) {
  shares.push(inverse(index));
}

function known(value) {
  const row = new Array(width).fill(0);

  if (0 >= 0 && 0 < row.length) {
    row[0] = value;
  }

  return row;
}

function solve(rows) {
  const values = known(1);

  for (let column = 1; column < width; column++) {
    const pivot = rows.findIndex(
      (row, index) => index >= column - 1 && (row[column] ?? 0) !== 0,
    );
    const [line = []] = pivot >= 0 ? rows.splice(pivot, 1) : [];
    const share = inverse(line[column] ?? 0);
    const own = line.map((value) => multiply(value, share, kModulo));

    for (const row of rows) {
      const factor = row[column] ?? 0;

      if (factor !== 0) {
        for (const [index, value] of own.entries()) {
          if (index >= 0 && index < row.length) {
            row[index] =
              ((row[index] ?? 0) + multiply(kModulo - factor, value, kModulo)) %
              kModulo;
          }
        }
      }
    }

    rows.splice(column - 1, 0, own);
  }

  for (let column = 1; column < width; column++) {
    if (column >= 0 && column < values.length) {
      values[column] = (kModulo - ((rows[column - 1] ?? [])[0] ?? 0)) % kModulo;
    }
  }

  return values;
}

function expected() {
  if (place === 1 || place === length) {
    return length;
  }

  const cells = new Map();
  const cellOf = (left, right) => left * 300 + right;
  const above = new Map();
  const rows = [];

  for (let left = 0; left < most; left++) {
    above.set(left, known(left + 1));
  }

  for (let left = 1; left + 1 < most; left++) {
    const row = new Array(width).fill(0);

    if (left >= 0 && left < row.length) {
      row[left] = 1;
    }
    cells.set(cellOf(left, 1), row);
  }

  for (let right = 1; right + 1 < most; right++) {
    let before = known(right + 1);

    for (let left = 1; left + right < most; left++) {
      const own = cells.get(cellOf(left, right)) ?? [];
      const over = above.get(left) ?? [];
      const whole = left + right + 1;
      const broken = multiply(whole, shares[whole - 1] ?? 0, kModulo);
      const next = new Array(width).fill(0);

      for (let index = 0; index < width; index++) {
        const cuts = ((before[index] ?? 0) + (over[index] ?? 0)) % kModulo;
        const rest =
          multiply(most, own[index] ?? 0, kModulo) +
          multiply(kModulo - broken, cuts, kModulo);

        if (index >= 0 && index < next.length) {
          next[index] = rest % kModulo;
        }
      }

      before = before.map(
        (value, index) => (value + (own[index] ?? 0)) % kModulo,
      );

      const under = over.map(
        (value, index) => (value + (own[index] ?? 0)) % kModulo,
      );

      above.set(left, under);

      if (whole === most) {
        rows.push(next);
        continue;
      }

      const grown = cells.get(cellOf(left + 1, right)) ?? [];
      const born = multiply(most - whole, shares[whole + 1] ?? 0, kModulo);
      const first = multiply(born, left + 1, kModulo);
      const second = inverse(born * (right + 1));

      for (let index = 0; index < width; index++) {
        const rest =
          (next[index] ?? 0) +
          multiply(kModulo - first, grown[index] ?? 0, kModulo);

        if (index >= 0 && index < next.length) {
          next[index] = multiply(rest % kModulo, second, kModulo);
        }
      }

      cells.set(cellOf(left, right + 1), next);
    }
  }

  const values = solve(rows);
  const goal = cells.get(cellOf(place - 1, length - place)) ?? [];

  return goal.reduce(
    (sum, value, index) =>
      (sum + multiply(value, values[index] ?? 0, kModulo)) % kModulo,
    0,
  );
}

console.log(expected());
