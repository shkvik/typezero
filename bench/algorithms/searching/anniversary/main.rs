use shared::read_ints;

fn largest(low: i64, high: i64, size: i64) -> i64 {
    let mut best = 1;
    let mut part = 1;

    while part * part <= high {
        for divisor in [part, high / part] {
            if divisor > best && high / divisor - (low - 1) / divisor >= size {
                best = divisor;
            }
        }

        part += 1;
    }

    best
}

fn fibonacci(index: i64, modulo: i64) -> (i64, i64) {
    if index == 0 {
        return (0, 1);
    }

    let (a, b) = fibonacci(index / 2, modulo);
    let even = a * ((2 * b - a + modulo) % modulo) % modulo;
    let odd = (a * a + b * b) % modulo;

    if index % 2 == 0 {
        (even, odd)
    } else {
        (odd, (even + odd) % modulo)
    }
}

fn main() {
    let numbers = read_ints();
    let modulo = numbers[0];
    println!("{}", fibonacci(largest(numbers[1], numbers[2], numbers[3]), modulo).0 % modulo);
}
