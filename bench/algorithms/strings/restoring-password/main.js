import { readText } from "../../shared/shared.js";

const code = readText();
const digits = [];

for (let index = 0; index < 10; index++) {
  digits.push(readText());
}

function main() {
  let password = "";

  for (let place = 0; place < 80; place += 10) {
    password += String(digits.indexOf(code.slice(place, place + 10)));
  }

  console.log(password);
}

main();
