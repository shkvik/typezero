import { readInt } from "../../../shared/shared.js";

const buttons = readInt();

function main() {
  let pushes = 0;

  for (let place = 1; place <= buttons; place++) {
    pushes += (buttons - place) * place + 1;
  }

  console.log(pushes);
}

main();
