import { Table, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [songs, total] = readPair();
const times = [];
const genres = [];

for (let index = 0; index < songs; index++) {
  const [time, genre] = readPair();

  times.push(time);
  genres.push(genre);
}

const ways = new Table(1 << songs, 4, 0);

function main() {
  let answer = 0;

  ways.set(0, 0, 1);

  for (let mask = 0; mask < 1 << songs; mask++) {
    let time = 0;

    for (const [index, own] of times.entries()) {
      time += ((mask >> index) & 1) * own;
    }

    for (let last = 0; last < 4; last++) {
      const count = ways.get(mask, last) % kModulo;

      if (count === 0) {
        continue;
      }

      if (time === total) {
        answer += count;
      }

      for (const [index, genre] of genres.entries()) {
        if (((mask >> index) & 1) === 0 && genre !== last) {
          ways.add(mask | (1 << index), genre, count);
        }
      }
    }
  }

  console.log(answer % kModulo);
}

main();
