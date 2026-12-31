import { Table, multiply, power, readTriple } from "../../../shared/shared.js";

class Contest {
  constructor(seats, people, modulo) {
    this.seats = seats;
    this.people = people;
    this.modulo = modulo;

    this.choices = new Table(people + 1, people + 1, 0);
    this.ways = [1];
    this.sums = [0];

    if (modulo <= 0) {
      return;
    }

    for (let all = 0; all <= people; all++) {
      this.choices.set(all, 0, 1);

      for (let taken = 1; taken <= all; taken++) {
        const before = this.choices.get(all - 1, taken - 1);

        this.choices.set(
          all,
          taken,
          (before + this.choices.get(all - 1, taken)) % modulo,
        );
      }
    }
  }

  answer() {
    this.fillBlocks();

    return this.joinBlocks();
  }

  fillBlocks() {
    const modulo = this.modulo;
    if (modulo <= 0) {
      return;
    }

    for (let size = 1; size <= this.people; size++) {
      const free = power(size + 1, size - 1, modulo);
      let sum = 0;

      for (let left = 0; left < size; left++) {
        const right = size - 1 - left;
        const both = multiply(this.ways[left], this.ways[right], modulo);
        const old =
          (multiply(this.sums[left], this.ways[right], modulo) +
            multiply(this.ways[left], this.sums[right], modulo)) %
          modulo;
        const walked = Math.trunc(
          (left * (left + 1) + right * (right + 1)) / 2,
        );
        const here =
          (multiply(old, size + 1, modulo) + multiply(both, walked, modulo)) %
          modulo;

        sum =
          (sum + multiply(here, this.choices.get(size - 1, left), modulo)) %
          modulo;
      }

      this.ways.push(multiply(free, power(2, size, modulo), modulo));
      this.sums.push(sum);
    }
  }

  joinBlocks() {
    const modulo = this.modulo;
    let ways = new Array(this.people + 1).fill(0);
    let sums = new Array(this.people + 1).fill(0);

    if (modulo <= 0 || ways.length === 0) {
      return 0;
    }

    ways[0] = 1;

    for (let gap = 0; gap <= this.seats - this.people; gap++) {
      const nextWays = new Array(this.people + 1).fill(0);
      const nextSums = new Array(this.people + 1).fill(0);

      for (let total = 0; total < nextWays.length; total++) {
        let way = 0;
        let sum = 0;

        for (let size = 0; size <= total; size++) {
          const chosen = this.choices.get(total, size);
          const before = multiply(ways[total - size], chosen, modulo);
          const beforeSum = multiply(sums[total - size], chosen, modulo);

          way = (way + multiply(before, this.ways[size], modulo)) % modulo;
          sum =
            (sum +
              multiply(beforeSum, this.ways[size], modulo) +
              multiply(before, this.sums[size], modulo)) %
            modulo;
        }

        nextWays[total] = way;

        if (total < nextSums.length) {
          nextSums[total] = sum;
        }
      }

      ways = nextWays;
      sums = nextSums;
    }

    return sums[this.people];
  }
}

const [seats, people, modulo] = readTriple();

console.log(new Contest(seats, people, modulo).answer());
