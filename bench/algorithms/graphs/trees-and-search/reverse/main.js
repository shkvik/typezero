import { readBigPair } from "../../../shared/shared.js";

const [from, to] = readBigPair();

function binary(value) {
  let text = "";

  for (let rest = value; rest > 0n; rest /= 2n) {
    text = `${rest % 2n}${text}`;
  }

  return text;
}

const start = binary(from);
const goal = binary(to);
const turned = (text) => [...text].reverse().join("");
const stripped = start.slice(0, Number(BigInt(start.lastIndexOf("1")) + 1n));
const cores = [stripped, turned(stripped), `${start}1`, turned(`${start}1`)];

function isReached(core) {
  for (
    let place = 0n;
    place + BigInt(core.length) <= BigInt(goal.length);
    place++
  ) {
    const before = goal.slice(0, Number(place));
    const after = goal.slice(Number(place + BigInt(core.length)));

    if (
      goal.slice(Number(place), Number(place + BigInt(core.length))) === core &&
      !before.includes("0") &&
      !after.includes("0")
    ) {
      return true;
    }
  }

  return false;
}

const isPossible = from === to || cores.some((core) => isReached(core));

console.log(isPossible ? "YES" : "NO");
