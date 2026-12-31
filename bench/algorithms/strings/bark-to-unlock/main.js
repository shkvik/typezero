import { readInt, readText } from "../../shared/shared.js";

const password = readText();
const words = [];

for (let left = readInt(); left > 0; left--) {
  words.push(readText());
}

const whole = words.includes(password);
const first = words.some((word) => word[1] === password[0]);
const second = words.some((word) => word[0] === password[1]);

console.log(whole || (first && second) ? "YES" : "NO");
