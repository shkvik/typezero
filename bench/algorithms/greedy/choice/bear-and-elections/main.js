import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const votes = readInts();

function main() {
  let bribed = 0;

  while (true) {
    const most = Math.max(0, ...votes.slice(1));

    if (votes[0] > most) {
      break;
    }

    const rival = votes.lastIndexOf(most);

    votes[rival] += -1;
    votes[0] += 1;
    bribed++;
  }

  console.log(bribed);
}

main();
