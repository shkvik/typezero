import { readText } from "../../../shared/shared.js";

const text = readText().toLowerCase();
function capitalized(own) {
  return `${own.slice(0, 1).toUpperCase()}${own.slice(1)}`;
}

function main() {
  let result = "";
  let word = "";
  let capital = true;

  for (const symbol of `${text} `) {
    if (symbol >= "a" && symbol <= "z") {
      word += symbol;
      continue;
    }

    if (word !== "") {
      result += result === "" ? "" : " ";
      result += capital ? capitalized(word) : word;
      capital = false;
      word = "";
    }

    if (symbol !== " ") {
      result += symbol;
      capital = symbol === ".";
    }
  }

  console.log(result);
}

main();
