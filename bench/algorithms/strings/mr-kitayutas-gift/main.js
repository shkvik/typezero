import { multiply, power, readInt, readText } from "../../shared/shared.js";

const kModulo = 10007;
const text = [...readText()];
const size = text.length;
const length = size + readInt();
const half = Math.trunc((length + 1) / 2);
const paths = new Array(size * size * (size + 1)).fill(0);
const ends = new Array(size + 1).fill(0);
const pairs = new Array(size + 1).fill(0);

paths[(size - 1) * (size + 1)] = 1;

for (let span = size - 1; span >= 0; span--) {
  for (let left = 0; left + span < size; left++) {
    const right = left + span;
    const cell = (left * size + right) * (size + 1);
    const isSame = text[left] === text[right];

    for (let red = 0; red < size; red++) {
      const count = paths[cell + red] % kModulo;

      if (count === 0) {
        continue;
      }

      if (!isSame) {
        paths[((left + 1) * size + right) * (size + 1) + red + 1] += count;
        paths[(left * size + right - 1) * (size + 1) + red + 1] += count;
      } else if (span <= 1) {
        ends[red] += count;
        pairs[red] += span === 1 ? count : 0;
      } else {
        const next = ((left + 1) * size + right - 1) * (size + 1);

        paths[next + red] += count;
      }
    }
  }
}

function product(one, other) {
  const result = new Array(one.length + other.length - 1).fill(0);

  for (const [i, a] of one.entries()) {
    if (a !== 0) {
      for (const [j, b] of other.entries()) {
        result[i + j] = (result[i + j] + multiply(a, b, kModulo)) % kModulo;
      }
    }
  }

  return result;
}

function powersOf(loops, most) {
  const list = [[1]];

  for (let step = 1; step <= most; step++) {
    list.push(product(list[step - 1] ?? [], [1, kModulo - loops]));
  }

  return list;
}

const reds = powersOf(24, size);
const greens = powersOf(25, Math.trunc(size / 2) + 1);

function coefficient(over, under, place) {
  let top = over;
  let bottom = under;
  let rest = place;

  while (rest > 0) {
    const turned = bottom.map((value, index) =>
      index % 2 === 0 ? value : (kModulo - value) % kModulo,
    );
    const parity = rest % 2;

    top = product(top, turned).filter((_, index) => index % 2 === parity);
    bottom = product(bottom, turned).filter((_, index) => index % 2 === 0);
    rest = Math.trunc(rest / 2);
  }

  return multiply(top[0], power(bottom[0], kModulo - 2, kModulo), kModulo);
}

function palindromes(counts, hasEnd) {
  const over = new Array(2 * size + 5).fill(0);

  for (let red = 0; red < size; red++) {
    const count = counts[red] % kModulo;
    const green = Math.trunc((size - red + 1) / 2);

    if (count === 0) {
      continue;
    }

    const rest = product(
      reds[size - red] ?? [],
      greens[Math.trunc(size / 2) + 1 - green] ?? [],
    );

    for (const [index, value] of rest.entries()) {
      const place = red + green + index;

      over[place] = (over[place] + multiply(value, count, kModulo)) % kModulo;
    }
  }

  const under = product(
    reds[size] ?? [],
    greens[Math.trunc(size / 2) + 1] ?? [],
  );

  return coefficient(
    over,
    hasEnd ? product(under, [1, kModulo - 26]) : under,
    half,
  );
}

function main() {
  let answer = palindromes(ends, true);

  if (length % 2 === 1) {
    answer = (answer - palindromes(pairs, false) + kModulo) % kModulo;
  }

  console.log(answer);
}

main();
