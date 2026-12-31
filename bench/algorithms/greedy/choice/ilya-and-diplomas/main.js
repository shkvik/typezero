import { readInt, readPair } from "../../../shared/shared.js";

const people = readInt();
const limits = Array.from({ length: 3 }, () => readPair());

function diplomas() {
  const given = limits.map((limit) => limit[0]);
  let left = people - given.reduce((sum, count) => sum + count, 0);

  return given.map((count, degree) => {
    const more = Math.min(left, (limits[degree]?.[1] ?? 0) - count);

    left -= more;

    return count + more;
  });
}

console.log(diplomas().join(" "));
