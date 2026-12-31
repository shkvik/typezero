import { readText } from "../../shared/shared.js";

function main() {
  let found = 0;

  for (const letter of readText()) {
    if (letter === "hello"[found]) {
      found++;
    }
  }

  console.log(found === 5 ? "YES" : "NO");
}

main();
