import { readInts } from "../../../shared/shared.js";

function triangle(size) {
  return size <= 0 ? 0 : Math.trunc((size * (size + 1)) / 2);
}

function distances(from, to, mark) {
  if (to <= from) {
    return 0;
  }

  if (from >= mark) {
    return triangle(to - mark) - triangle(from - mark);
  }

  if (to <= mark) {
    return triangle(mark - from - 1) - triangle(mark - to - 1);
  }

  return triangle(mark - from - 1) + triangle(to - mark);
}

class Castle {
  constructor(size, low, side) {
    this.size = size;
    this.low = low;

    this.high = { x: low.x + side - 1, y: low.y + side - 1 };
  }

  sensors() {
    return [
      this.low,
      this.high,
      { x: this.low.x, y: this.high.y },
      { x: this.high.x, y: this.low.y },
    ];
  }

  canFinish(from, left) {
    const needed = this.sensors().map((sensor) => this.spent(from, sensor));

    if (needed[0] > left[0] || needed[1] > left[1] || needed[2] > left[2]) {
      return false;
    }

    const width = this.high.x - Math.max(from.x, this.low.x);
    const height = this.high.y - Math.max(from.y, this.low.y);
    const cells = width > 0 && height > 0 ? width * height : 0;
    const flips = Math.min(cells, Math.trunc((left[2] - needed[2]) / 2));

    return needed[3] - 2 * flips <= left[3];
  }

  spent(from, sensor) {
    let x = from.x;
    let y = from.y;
    let sum = 0;
    const right = (to) => {
      if (to > x) {
        sum += distances(x, to, sensor.x) + (to - x) * Math.abs(y - sensor.y);
        x = to;
      }
    };
    const up = (to) => {
      if (to > y) {
        sum += distances(y, to, sensor.y) + (to - y) * Math.abs(x - sensor.x);
        y = to;
      }
    };

    right(this.low.x);
    up(this.low.y);
    up(this.high.y);
    right(this.high.x);
    right(this.size);
    up(this.size);

    return sum;
  }
}

const [size = 0, limit = 0, a = 0, b = 0, side = 0] = readInts();
const castle = new Castle(size, { x: a, y: b }, side);
const sensors = castle.sensors();

function main() {
  let place = { x: 1, y: 1 };
  let left = sensors.map(() => limit);

  if (castle.canFinish(place, left)) {
    const steps = [];

    while (place.x < size || place.y < size) {
      const spend = (next) =>
        left.map((rest, index) => {
          const sensor = sensors[index] ?? next;

          return (
            rest - Math.abs(sensor.x - next.x) - Math.abs(sensor.y - next.y)
          );
        });
      const right = { x: place.x + 1, y: place.y };

      if (place.x < size && castle.canFinish(right, spend(right))) {
        left = spend(right);
        place = right;
        steps.push("R");
      } else {
        const up = { x: place.x, y: place.y + 1 };

        left = spend(up);
        place = up;
        steps.push("U");
      }
    }

    console.log(steps.join(""));
  } else {
    console.log("Impossible");
  }
}

main();
