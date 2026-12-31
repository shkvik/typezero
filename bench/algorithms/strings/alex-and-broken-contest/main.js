import { readText } from "../../shared/shared.js";

const name = readText();

function main() {
  let found = 0;

  for (const friend of ["Danil", "Olya", "Slava", "Ann", "Nikita"]) {
    found += name.split(friend).length - 1;
  }

  console.log(found === 1 ? "YES" : "NO");
}

main();
