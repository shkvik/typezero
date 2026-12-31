import { readInts } from "../../../shared/shared.js";

for (let row = 0; row < 5; row++) {
  const place = readInts().indexOf(1);

  if (place >= 0) {
    console.log(Math.abs(row - 2) + Math.abs(place - 2));
  }
}
