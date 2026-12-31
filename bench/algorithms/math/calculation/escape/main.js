import { readInt } from "../../../shared/shared.js";

const princess = readInt();
const dragon = readInt();
const delay = readInt();
const fixing = readInt();
const castle = readInt();

function bijous() {
  if (dragon <= princess) {
    return 0;
  }

  let count = 0;
  let place = princess * delay;

  while (true) {
    place += (princess * place) / (dragon - princess);

    if (place > castle - 0.000000001) {
      return count;
    }

    count++;
    place += princess * (place / dragon + fixing);
  }
}

console.log(bijous());
