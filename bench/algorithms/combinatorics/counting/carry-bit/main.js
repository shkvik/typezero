import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const MODULO = 1000000007;

function solve(length, carries) {
  const powers = [1];
  for (let index = 0; index < length; index++) {
    powers.push((powers[index] * 3) % MODULO);
  }
  if (carries === 0) {
    return powers[length];
  }
  const factorials = new Factorials(length, MODULO);
  const zeros = length - carries;
  let total = 0;
  for (let groups = 1; groups <= carries; groups++) {
    const ones = factorials.choose(carries - 1, groups - 1);
    const closed = multiply(factorials.choose(zeros, groups), powers[length - 2 * groups] ?? 0, MODULO);
    const open = multiply(factorials.choose(zeros, groups - 1), powers[length - 2 * groups + 1] ?? 0, MODULO);
    total = (total + multiply(ones, (closed + open) % MODULO, MODULO)) % MODULO;
  }
  return total;
}

console.log(solve(...readPair()));
