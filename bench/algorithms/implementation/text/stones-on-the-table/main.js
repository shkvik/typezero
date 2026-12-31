import { readInt, readText } from "../../../shared/shared.js";

readInt();

const stones = [...readText()];

console.log(
  stones.filter((stone, index) => index > 0 && stone === stones[index - 1])
    .length,
);
