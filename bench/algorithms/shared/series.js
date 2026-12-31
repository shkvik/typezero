// Power series modulo a prime below 2^30, multiplied by the number theoretic transform.
import { power } from "./shared.js";

export class Series {
  /** The size is a power of two, at least twice the length of the longest product. */
  constructor(size, modulo) {
    this.modulo = modulo;
    this.roots = new Float64Array(size);
    this.inverses = [0, 1];

    let base = 2;

    while (power(base, (modulo - 1) / 2, modulo) === 1) {
      base++;
    }

    for (let half = 1; half < size; half *= 2) {
      const step = power(base, (modulo - 1) / (2 * half), modulo);
      let root = 1;

      for (let index = 0; index < half; index++) {
        this.roots[half + index] = root;
        root = this.times(root, step);
      }
    }

    for (let index = 2; index <= size; index++) {
      const near = modulo - Math.floor(modulo / index);

      this.inverses.push(this.times(near, this.inverses[modulo % index]));
    }
  }

  product(one, other, size) {
    const first = this.spectrum(one.slice(0, size), 2 * size);
    const second = this.spectrum(other.slice(0, size), 2 * size);
    const result = this.joined(first, second);

    this.restore(result);

    return result.slice(0, size);
  }

  inverse(series, size) {
    let result = [power(series[0], this.modulo - 2, this.modulo)];

    for (let known = 1; known < size; known *= 2) {
      const own = this.spectrum(series.slice(0, 2 * known), 4 * known);
      const next = this.spectrum(result, 4 * known);

      for (const [index, value] of own.entries()) {
        const left = 2 - this.times(value, next[index]);

        next[index] = this.times(next[index], left < 0 ? left + this.modulo : left);
      }

      this.restore(next);
      result = next.slice(0, 2 * known);
    }

    return result;
  }

  exponent(series, size) {
    let result = Float64Array.of(1);

    for (let known = 2; known <= size; known *= 2) {
      const slope = this.derivative(result);
      const log = this.integral(this.product(slope, this.inverse(result, known), known));
      const change = log.map((value, index) => {
        const left = (series[index] ?? 0) - value;

        return left < 0 ? left + this.modulo : left;
      });

      change[0] = 1;
      result = this.product(result, change, known);
    }

    return result;
  }

  logarithm(series, size) {
    return this.integral(this.product(this.derivative(series), this.inverse(series, size), size));
  }

  power(series, exponent, size) {
    return this.exponent(this.scaled(this.logarithm(series, size), exponent), size);
  }

  scaled(series, factor) {
    const near = ((factor % this.modulo) + this.modulo) % this.modulo;

    return series.map((value) => this.times(value, near));
  }

  sum(one, other) {
    return one.map((value, index) => (value + other[index]) % this.modulo);
  }

  /** One minus the series. */
  fromOne(series) {
    const result = series.map((value) => (this.modulo - value) % this.modulo);

    result[0] = (result[0] + 1) % this.modulo;

    return result;
  }

  /** The transform of a series, for products that are added up before going back. */
  spectrum(series, size) {
    const values = new Float64Array(size);

    values.set(series);

    for (let half = size / 2; half >= 1; half /= 2) {
      for (let start = 0; start < size; start += 2 * half) {
        for (let index = start; index < start + half; index++) {
          const a = values[index];
          const b = values[index + half];
          const sum = a + b;

          values[index] = sum >= this.modulo ? sum - this.modulo : sum;
          values[index + half] = this.times(a - b + this.modulo, this.roots[half + index - start]);
        }
      }
    }

    return values;
  }

  joined(one, other) {
    return one.map((value, index) => this.times(value, other[index]));
  }

  /** Turns a product of transforms back into a series. */
  restore(values) {
    for (let half = 1; half < values.length; half *= 2) {
      for (let start = 0; start < values.length; start += 2 * half) {
        for (let index = start; index < start + half; index++) {
          const a = values[index];
          const b = this.times(values[index + half], this.roots[half + index - start]);
          const sum = a + b;
          const left = a - b;

          values[index] = sum >= this.modulo ? sum - this.modulo : sum;
          values[index + half] = left < 0 ? left + this.modulo : left;
        }
      }
    }

    const share = power(values.length, this.modulo - 2, this.modulo);

    values.subarray(1).reverse();

    for (let index = 0; index < values.length; index++) {
      values[index] = this.times(values[index], share);
    }
  }

  /** The product does not fit into a double: the quotient is found in doubles, the rest in the low 32 bits. */
  times(a, b) {
    const quotient = Math.floor((a * b) / this.modulo);
    const rest = (Math.imul(a, b) - Math.imul(quotient, this.modulo)) | 0;

    if (rest < 0) {
      return rest + this.modulo;
    }

    return rest >= this.modulo ? rest - this.modulo : rest;
  }

  derivative(series) {
    const result = new Float64Array(series.length);

    for (let index = 1; index < series.length; index++) {
      result[index - 1] = this.times(series[index], index);
    }

    return result;
  }

  integral(series) {
    const result = new Float64Array(series.length);

    for (let index = 1; index < series.length; index++) {
      result[index] = this.times(series[index - 1], this.inverses[index]);
    }

    return result;
  }
}
