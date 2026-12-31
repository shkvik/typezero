import { readTriple } from "../../../shared/shared.js";

const [a, b, stones] = readTriple();

function common(one, other) {
  return other === 0 ? one : common(other, one % other);
}

function main() {
  let left = stones;
  let turn = 0;

  while (true) {
    const taken = common(turn === 0 ? a : b, left);

    if (taken > left) {
      break;
    }

    left -= taken;
    turn = 1 - turn;
  }

  console.log(1 - turn);
}

main();
