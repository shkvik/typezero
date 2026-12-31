import { readInt, readPair } from "../../../shared/shared.js";

const rounds = readInt();

function main() {
  let balance = 0;

  for (let round = 0; round < rounds; round++) {
    const [mishka, chris] = readPair();

    balance += mishka > chris ? 1 : mishka < chris ? -1 : 0;
  }

  if (balance === 0) {
    console.log("Friendship is magic!^^");
  } else {
    console.log(balance > 0 ? "Mishka" : "Chris");
  }
}

main();
