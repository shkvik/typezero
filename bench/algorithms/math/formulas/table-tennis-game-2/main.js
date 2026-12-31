import { readTriple } from "../../../shared/shared.js";

const [points, misha, vanya] = readTriple();

if (points > 0) {
  const first = Math.trunc(misha / points);
  const second = Math.trunc(vanya / points);
  const isBroken =
    (first === 0 && vanya % points !== 0) ||
    (second === 0 && misha % points !== 0);

  console.log(isBroken ? -1 : first + second);
}
