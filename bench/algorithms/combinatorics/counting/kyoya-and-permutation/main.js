import { readPair } from "../../../shared/shared.js";

const [size, order] = readPair();
const ways = [1, 1];

while (ways.length <= size) {
  ways.push(ways[ways.length - 1] + ways[ways.length - 2]);
}

const permutation = [];

function main() {
  let rest = order;

  while (permutation.length < size) {
    const place = permutation.length + 1;
    const still = ways[size - place];

    if (rest <= still) {
      permutation.push(place);
    } else {
      rest -= still;
      permutation.push(place + 1);
      permutation.push(place);
    }
  }

  console.log(permutation.join(" "));
}

main();
