import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [count, least, length] = readTriple();
const factorials = new Factorials(2 * count + 1, kModulo);
const shares = [];

for (let exponent = 0; exponent <= count; exponent++) {
  const middle = factorials.choose(2 * exponent, exponent);
  const whole = multiply(middle, 2 * exponent + 1, kModulo);
  const share = power(whole, kModulo - 2, kModulo);

  shares.push(multiply(share, power(2, exponent, kModulo), kModulo));
}

function main() {
  let answer = 0;

  for (let covering = least; covering <= count; covering++) {
    let own = 0;

    for (let more = 0; covering + more <= count; more++) {
      const ways = factorials.choose(count - covering, more);
      const part = multiply(ways, shares[covering + more], kModulo);

      own += more % 2 === 0 ? part : kModulo - part;
    }

    answer =
      (answer +
        multiply(own % kModulo, factorials.choose(count, covering), kModulo)) %
      kModulo;
  }

  console.log(multiply(answer, length % kModulo, kModulo));
}

main();
