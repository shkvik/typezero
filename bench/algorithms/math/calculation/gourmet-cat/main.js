import { readTriple } from "../../../shared/shared.js";

const kWeek = [
  "fish",
  "rabbit",
  "chicken",
  "fish",
  "chicken",
  "rabbit",
  "fish",
];

function daysFrom(start, fish, rabbit, chicken) {
  const left = { fish, rabbit, chicken };

  for (let days = 0; ; days++) {
    const food = kWeek[(start + days) % 7] ?? "fish";

    if (left[food] === 0) {
      return days;
    }

    left[food]--;
  }
}

const [fish, rabbit, chicken] = readTriple();
const weeks = Math.min(
  Math.trunc(fish / 3),
  Math.trunc(rabbit / 2),
  Math.trunc(chicken / 2),
);
const days = kWeek.map((_, start) =>
  daysFrom(start, fish - 3 * weeks, rabbit - 2 * weeks, chicken - 2 * weeks),
);

console.log(7 * weeks + Math.max(0, ...days));
