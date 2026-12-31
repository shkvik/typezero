import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [cards, jokers] = readPair();
const inverses = [0, 1];

function main() {
  let harmonic = 1;

  for (let index = 2; index <= Math.max(cards, jokers + 1); index++) {
    const own = multiply(
      kModulo - Math.trunc(kModulo / index),
      inverses[kModulo % index],
      kModulo,
    );

    inverses.push(own);

    if (index <= cards) {
      harmonic = (harmonic + own) % kModulo;
    }
  }

  const draws = (multiply(cards, inverses[jokers + 1], kModulo) + 1) % kModulo;

  console.log(
    multiply(
      draws,
      (multiply(jokers, harmonic, kModulo) + 1) % kModulo,
      kModulo,
    ) % kModulo,
  );
}

main();
