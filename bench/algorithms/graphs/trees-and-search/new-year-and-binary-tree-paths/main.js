import { readInt } from "../../../shared/shared.js";

const total = readInt();

function straight() {
  let paths = 0;

  for (let nodes = 1; nodes < 60; nodes++) {
    const least = 2 ** nodes - 1;

    if (least > total) {
      break;
    }

    let rest = total % Math.max(1, least);

    for (let length = nodes - 1; length > 0; length--) {
      const more = 2 ** length - 1;

      if (rest >= more) {
        rest -= more;
      }
    }

    if (rest === 0) {
      paths++;
    }
  }

  return paths;
}

function choices(left, right, taken, target) {
  const bits = Math.max(left, right);

  if (
    target % 2 !== 0 ||
    Math.floor(target / 2 ** Math.max(0, bits + 1)) !== 0
  ) {
    return 0;
  }

  let calm = new Array(taken + 1).fill(0);
  let carried = new Array(taken + 1).fill(0);

  if (0 >= 0 && 0 < calm.length) {
    calm[0] = 1;
  }

  for (let bit = 1; bit <= bits; bit++) {
    const wanted = Math.floor(target / 2 ** bit) & 1;
    const most = (bit < left ? 1 : 0) + (bit < right ? 1 : 0);
    const nextCalm = new Array(taken + 1).fill(0);
    const nextCarried = new Array(taken + 1).fill(0);

    for (let own = 0; own <= most; own++) {
      const ways = own === 1 ? most : 1;

      for (let count = 0; count + own <= taken; count++) {
        const place = count + own;

        if (own === 0 || (own === 1 && wanted === 1)) {
          const source = own % 2 === wanted ? calm : carried;

          if (place >= 0 && place < nextCalm.length) {
            nextCalm[place] += ways * (source[count] ?? 0);
          }
        } else {
          const source = own % 2 === wanted ? calm : carried;

          if (place >= 0 && place < nextCarried.length) {
            nextCarried[place] += ways * (source[count] ?? 0);
          }
        }
      }
    }

    calm = nextCalm;
    carried = nextCarried;
  }

  return calm[taken] ?? 0;
}

function bent() {
  let paths = 0;

  for (let right = 1; right < 52; right++) {
    for (let left = 1; left < 52; left++) {
      const free = total - 2 ** right + 1;
      const share = 2 * 2 ** left + 2 * 2 ** right - 3;

      if (free < share) {
        break;
      }

      const rest = free % Math.max(1, share);

      for (let taken = 0; taken <= left + right - 2; taken++) {
        paths += choices(left, right, taken, rest + taken);
      }
    }
  }

  return paths;
}

console.log(straight() + bent());
