import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const kFar = 1000;

function main() {
  let costs = [0, kFar, kFar];

  for (const kind of readInts()) {
    const [rest = 0, contest = 0, sport = 0] = costs;

    costs = [
      Math.min(rest, contest, sport) + 1,
      kind % 2 === 1 ? Math.min(rest, sport) : kFar,
      kind >= 2 ? Math.min(rest, contest) : kFar,
    ];
  }

  console.log(Math.min(kFar, ...costs));
}

main();
