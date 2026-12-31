import { readPair } from "../../../shared/shared.js";

function main() {
  let [large, small] = readPair();
  let turn = 0;

  while (true) {
    const ways = [
      { large: 2, small: 2 },
      { large: 1, small: 12 },
      { large: 0, small: 22 },
    ];

    if (turn === 1) {
      ways.reverse();
    }

    const way = ways.find((own) => own.large <= large && own.small <= small);

    if (way === undefined) {
      break;
    }

    large -= way.large;
    small -= way.small;
    turn = 1 - turn;
  }

  console.log(turn === 0 ? "Hanako" : "Ciel");
}

main();
