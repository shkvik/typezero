import { multiply, readInt, readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const students = readInt();
const single = readInts().filter((limit) => limit === 1).length;
const orders = [1, 1];

for (let count = 2; count <= single; count++) {
  const paired = (count - 1) * orders[count - 2];

  orders.push((orders[count - 1] + paired) % kModulo);
}

function main() {
  let ways = orders[single];

  for (let count = single + 1; count <= students; count++) {
    ways = multiply(ways, count, kModulo);
  }

  console.log(ways);
}

main();
