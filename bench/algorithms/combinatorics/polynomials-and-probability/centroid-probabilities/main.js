import {
  Factorials,
  multiply,
  power,
  readInt,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const size = readInt();
const factorials = new Factorials(size, kModulo);
const half = Math.trunc((size - 1) / 2);
const answers = [];

function main() {
  let later = 0;

  for (let vertex = size; vertex >= 1; vertex--) {
    const orders = multiply(
      factorials.of(size - vertex),
      factorials.of(vertex - 1),
      kModulo,
    );
    const large =
      vertex === 1
        ? factorials.of(size - 1)
        : multiply(orders, factorials.choose(half, vertex - 1), kModulo);
    const share = multiply(later, power(vertex, kModulo - 2, kModulo), kModulo);
    const own = (large - share + kModulo) % kModulo;

    answers.push(own);
    later = (later + own) % kModulo;
  }

  answers.reverse();
  console.log(answers.join(" "));
}

main();
