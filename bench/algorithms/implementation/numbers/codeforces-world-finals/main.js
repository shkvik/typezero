import { readText } from "../../../shared/shared.js";

const readDate = () =>
  readText()
    .split(".")
    .map((part) => Number(part));
const [day = 1, month = 1, year = 1] = readDate();
const birth = readDate();
const kDays = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

function isAdult(ownDay, ownMonth, ownYear) {
  if (ownMonth < 1 || ownMonth > 12 || ownDay < 1 || ownYear < 1) {
    return false;
  }

  const extra = ownMonth === 2 && ownYear % 4 === 0 ? 1 : 0;

  if (ownDay > kDays[ownMonth - 1] + extra) {
    return false;
  }

  const now = (year * 12 + month) * 31 + day;

  return ((ownYear + 18) * 12 + ownMonth) * 31 + ownDay <= now;
}

function main() {
  let isPossible = false;

  for (const [i, a] of birth.entries()) {
    for (const [j, b] of birth.entries()) {
      if (i !== j) {
        isPossible ||= isAdult(a, b, birth[3 - i - j]);
      }
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
