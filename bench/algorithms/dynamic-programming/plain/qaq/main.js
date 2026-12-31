import { readText } from "../../../shared/shared.js";

function main() {
  let eyes = 0;
  let mouths = 0;
  let faces = 0;

  for (const letter of readText()) {
    if (letter === "Q") {
      faces += mouths;
      eyes++;
    } else if (letter === "A") {
      mouths += eyes;
    }
  }

  console.log(faces);
}

main();
