import { readInt, readText } from "../../shared/shared.js";

const size = readInt();
const rows = Array.from({ length: size }, () => readText());

class Game {
  constructor() {
    this.known = new Map();
    this.letters = [];

    for (let diagonal = 0; diagonal < 2 * size - 1; diagonal++) {
      const places = new Map();

      for (const [row, line] of rows.entries()) {
        const letter = line[diagonal - row];

        if (letter !== undefined) {
          places.set(letter, (places.get(letter) ?? 0) | (1 << row));
        }
      }

      this.letters.push(places);
    }
  }

  play() {
    return this.valueOf(rows[0]?.charAt(0) ?? "") + this.best(0, 1);
  }

  valueOf(letter) {
    switch (letter) {
      case "a":
        return 1;
      case "b":
        return -1;
      default:
        return 0;
    }
  }

  best(diagonal, mask) {
    if (diagonal === 2 * size - 2) {
      return 0;
    }

    const key = mask * 64 + diagonal;
    const known = this.known.get(key);
    if (known !== undefined) {
      return known;
    }

    const isFirst = diagonal % 2 === 1;
    const reach = mask | (mask << 1);
    let best = undefined;

    const nextLetters = this.letters[diagonal + 1] ?? new Map();

    for (const [letter, places] of [...nextLetters]) {
      const next = places & reach;
      if (next === 0) {
        continue;
      }

      const value = this.valueOf(letter) + this.best(diagonal + 1, next);

      if (best === undefined || (isFirst ? value > best : value < best)) {
        best = value;
      }
    }

    const result = best ?? 0;

    this.known.set(key, result);

    return result;
  }
}

const score = new Game().play();

console.log(score > 0 ? "FIRST" : score < 0 ? "SECOND" : "DRAW");
