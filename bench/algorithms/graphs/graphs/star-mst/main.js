import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [vertices, weights] = readPair();
const factorials = new Factorials(vertices, kModulo);

function main() {
  let ways = new Array(vertices).fill(0);

  ways[0] = 1;

  for (let weight = 1; weight <= weights; weight++) {
    const next = new Array(vertices).fill(0);
    const free = weights - weight + 1;
    const powers = [1];

    for (let index = 1; index <= vertices * vertices; index++) {
      powers.push(multiply(powers[index - 1], free, kModulo));
    }

    for (let done = 0; done < vertices; done++) {
      for (let added = 0; done + added < vertices; added++) {
        const edges = done * added + Math.trunc((added * (added - 1)) / 2);
        const chosen = factorials.choose(done + added, added);
        const own = multiply(ways[done], chosen, kModulo);
        const sum = next[done + added] + multiply(own, powers[edges], kModulo);

        next[done + added] = sum % kModulo;
      }
    }

    ways = next;
  }

  console.log(ways[vertices - 1]);
}

main();
