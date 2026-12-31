import { maxBig, readBigInts } from "../../../shared/shared.js";

const [most = 0n, redJoy = 0n, blueJoy = 0n, red = 1n, blue = 1n] =
  readBigInts();

function main() {
  let best = 0n;

  for (let count = 0n; count <= 100000n; count++) {
    if (red > 0n && blue > 0n) {
      if (count * red <= most) {
        const rest = (most - count * red) / blue;

        best = maxBig(best, count * redJoy + rest * blueJoy);
      }

      if (count * blue <= most) {
        const rest = (most - count * blue) / red;

        best = maxBig(best, count * blueJoy + rest * redJoy);
      }
    }
  }

  console.log(String(best));
}

main();
