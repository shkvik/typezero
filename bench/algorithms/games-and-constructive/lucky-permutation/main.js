import { readInt } from "../../shared/shared.js";

const size = readInt();

if (size % 4 > 1) {
  console.log(-1);
} else {
  const lucky = new Array(size + 1).fill(0);

  lucky[Math.trunc((size + 1) / 2)] = Math.trunc((size + 1) / 2);

  for (let place = 1; place + 1 <= Math.trunc(size / 2); place += 2) {
    lucky[place] = place + 1;
    lucky[place + 1] = size - place + 1;
    lucky[size - place + 1] = size - place;
    lucky[size - place] = place;
  }

  console.log(lucky.slice(1).join(" "));
}
