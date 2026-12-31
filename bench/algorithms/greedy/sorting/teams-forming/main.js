import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const skills = readInts().sort((a, b) => a - b);

function main() {
  let problems = 0;

  for (let index = 1; index < skills.length; index += 2) {
    problems += skills[index] - skills[index - 1];
  }

  console.log(problems);
}

main();
