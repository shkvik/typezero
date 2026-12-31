import { readInt, readTriple } from "../../shared/shared.js";

const circles = [];

for (let left = readInt(); left > 0; left--) {
  const [x, y, radius] = readTriple();

  circles.push({ x, y, radius });
}

function meeting(one, other) {
  const x = other.x - one.x;
  const y = other.y - one.y;
  const square = x * x + y * y;
  const sum = one.radius + other.radius;
  const difference = one.radius - other.radius;

  if (square === 0 || square > sum * sum || square < difference * difference) {
    return [];
  }

  const wide = x;
  const high = y;
  const own = one.radius * one.radius;
  const along = (square + own - other.radius * other.radius) / (2 * square);
  const middle = {
    x: one.x + along * wide,
    y: one.y + along * high,
  };

  if (square === sum * sum || square === difference * difference) {
    return [middle];
  }

  const aside = Math.sqrt(Math.max(0, own / square - along * along));

  return [
    { x: middle.x - aside * high, y: middle.y + aside * wide },
    { x: middle.x + aside * high, y: middle.y - aside * wide },
  ];
}

function collect(points, more) {
  for (const point of more) {
    const known = points.some(
      (other) =>
        Math.abs(other.x - point.x) + Math.abs(other.y - point.y) < 1e-7,
    );

    if (!known) {
      points.push({ x: point.x, y: point.y });
    }
  }
}

function regions() {
  const all = [];
  const parts = circles.map((_, index) => index);
  let arcs = 0;

  for (const [index, circle] of circles.entries()) {
    const own = [];

    for (const [other, neighbour] of circles.entries()) {
      const points = other === index ? [] : meeting(circle, neighbour);

      collect(own, points);

      if (points.length > 0) {
        const from = parts[index];
        const to = parts[other];

        for (let place = 0; place < parts.length; place++) {
          if (parts[place] === from) {
            parts[place] = to;
          }
        }
      }
    }

    arcs += own.length;
    collect(all, own);
  }

  return arcs - all.length + new Set(parts).size + 1;
}

console.log(regions());
