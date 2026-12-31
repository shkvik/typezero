import { readInt } from "../../../shared/shared.js";

const rubles = readInt();
const dollar = readInt();
const euro = 5 * readInt();

function main() {
  let best = rubles;

  for (let bills = 0; bills * euro <= rubles; bills++) {
    if (dollar > 0) {
      best = Math.min(best, (rubles - bills * euro) % dollar);
    }
  }

  console.log(best);
}

main();
