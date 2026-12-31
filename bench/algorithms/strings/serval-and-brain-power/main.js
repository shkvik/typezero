import { Table, readText } from "../../shared/shared.js";

const letters = [...readText()].map((letter) =>
  "abcdefghijklmnopqrstuvwxyz".indexOf(letter),
);
const size = letters.length;

function twice() {
  let best = 0;

  for (let middle = 1; middle < size; middle++) {
    const common = new Table(middle + 1, size - middle + 1, 0);

    for (let i = 1; i <= middle; i++) {
      for (let j = 1; j <= size - middle; j++) {
        const isSame = letters[i - 1] === letters[middle + j - 1];
        const value = isSame
          ? common.get(i - 1, j - 1) + 1
          : Math.max(common.get(i - 1, j), common.get(i, j - 1));

        common.set(i, j, value);
        best = Math.max(best, value);
      }
    }
  }

  return 2 * best;
}

function commonOfThree(first, second) {
  const width = second - first + 1;
  const depth = size - second + 1;
  const cells = new Array((first + 1) * width * depth).fill(0);
  const row = width * depth;

  for (let i = 1; i <= first; i++) {
    const letter = letters[i - 1];

    for (let j = 1; j < width; j++) {
      const isPair = letter === letters[first + j - 1];

      for (let k = 1; k < depth; k++) {
        const cell = i * row + j * depth + k;

        if (isPair && letter === letters[second + k - 1]) {
          cells[cell] = cells[cell - row - depth - 1] + 1;
        } else {
          const value = Math.max(
            cells[cell - row],
            cells[cell - depth],
            cells[cell - 1],
          );

          cells[cell] = value;
        }
      }
    }
  }

  return cells[cells.length - 1];
}

function thrice() {
  let best = 0;

  for (let first = 1; first < size; first++) {
    for (let second = first + 1; second < size; second++) {
      const most = Math.min(first, second - first, size - second);

      if (most > best) {
        best = Math.max(best, commonOfThree(first, second));
      }
    }
  }

  return 3 * best;
}

const later = new Table(size + 1, 26, size);

for (let place = size - 1; place >= 0; place--) {
  for (let letter = 0; letter < 26; letter++) {
    const isHere = letters[place] === letter;

    later.set(place, letter, isHere ? place : later.get(place + 1, letter));
  }
}

function repeats(word) {
  let place = 0;
  let count = 0;

  while (true) {
    for (const letter of word) {
      place = later.get(place, letter) + 1;

      if (place > size) {
        return count;
      }
    }

    count++;
  }
}

function many() {
  let best = 0;

  for (let start = 0; start < size; start += 16) {
    const block = letters.slice(start, start + 16);

    for (let mask = 1; mask < 1 << block.length; mask++) {
      const word = [];

      for (const [index, letter] of block.entries()) {
        if (((mask >> index) & 1) === 1) {
          word.push(letter);
        }
      }

      const count = repeats(word);

      if (count >= 2) {
        best = Math.max(best, count * word.length);
      }
    }
  }

  return best;
}

console.log(Math.max(twice(), thrice(), many()));
