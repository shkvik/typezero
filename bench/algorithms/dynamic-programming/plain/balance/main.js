import { readInt, readText } from "../../../shared/shared.js";

const kModulo = 51123987;

readInt();

const letters = [...readText()];
const size = letters.length;
const most = Math.trunc((size + 2) / 3);
const width = most + 1;
const stride = width * width;
const next = [..."abc"].map((letter) => {
  const places = new Array(size + 1).fill(size);

  for (let place = size - 1; place >= 0; place--) {
    const later = places[place + 1];

    places[place] = letters[place] === letter ? place : later;
  }

  return places;
});
const [nextA = [], nextB = [], nextC = []] = next;

function balanced() {
  let total = 0;
  let layer = new Array(stride * (size + 1)).fill(0);

  layer[0] = 1;

  for (let a = 0; a <= most; a++) {
    const after = new Array(stride * (size + 1)).fill(0);

    for (let b = 0; b <= most; b++) {
      for (let c = 0; c <= most; c++) {
        const cell = (b * width + c) * (size + 1);
        const isWhole = a + b + c === size;
        const isEven = Math.max(a, b, c) - Math.min(a, b, c) <= 1 && isWhole;

        for (let place = 0; place < size; place++) {
          const ways = layer[cell + place] % kModulo;

          if (ways === 0) {
            continue;
          }

          if (isEven) {
            total = (total + ways) % kModulo;
          }

          const toA = nextA[place];
          const toB = nextB[place];
          const toC = nextC[place];

          if (toA < size) {
            after[cell + toA] += ways;
          }

          if (toB < size && b < most) {
            layer[cell + width * (size + 1) + toB] += ways;
          }

          if (toC < size && c < most) {
            layer[cell + size + 1 + toC] += ways;
          }
        }
      }
    }

    layer = after;
  }

  return total;
}

console.log(balanced());
