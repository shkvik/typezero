import { Table, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 777777777;
const [people, liars] = readPair();
const choose = new Table(people + 1, people + 1, 0);

for (let row = 0; row <= people; row++) {
  choose.set(row, 0, 1);

  for (let taken = 1; taken <= row; taken++) {
    const sum = choose.get(row - 1, taken - 1) + choose.get(row - 1, taken);

    choose.set(row, taken, sum % kModulo);
  }
}

function main() {
  let ways = new Table(people + 1, people + 1, 0);

  ways.set(0, 0, 1);

  for (let answer = 1; answer <= people; answer++) {
    const next = new Table(people + 1, people + 1, 0);

    for (let used = 0; used <= people; used++) {
      for (let lying = 0; lying <= used; lying++) {
        const count = ways.get(used, lying) % kModulo;

        for (let said = 0; said <= people - used; said++) {
          const places = choose.get(people - used, said);
          const added = said === answer ? 0 : said;

          next.add(
            used + said,
            lying + added,
            multiply(count, places, kModulo),
          );
        }
      }
    }

    ways = next;
  }

  console.log(ways.get(people, liars) % kModulo);
}

main();
