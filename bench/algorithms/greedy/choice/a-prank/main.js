import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const values = [0, ...readInts(), 1001];

function longestErased() {
  let longest = 0;
  let run = 1;

  values.forEach((value, index) => {
    const isNext = index > 0 && value === (values[index - 1] ?? 0) + 1;

    run = isNext ? run + 1 : 1;
    longest = Math.max(longest, run - 2);
  });

  return longest;
}

console.log(longestErased());
