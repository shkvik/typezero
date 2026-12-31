use shared::{power, read_int};

const MODULO: i64 = 1_000_000_007;
const HALF: i64 = (MODULO + 1) / 2;

fn times(a: i64, b: i64) -> i64 {
    (a % MODULO) * (b % MODULO) % MODULO
}

fn main() {
    let most = read_int();
    let sixth = power(6, MODULO - 2, MODULO);
    let last = most % MODULO;
    let ones = times(times(last, last + 1), HALF);
    let squares = times(times(last, last + 1), times(2 * last + 1, sixth));
    let base = times(last + 1, ones) + MODULO - squares;
    // Sums of the second, fourth and sixth powers of the coordinates up to each one, on both sides.
    let mut sums = vec![[0; 3]];
    let mut y = 1;

    while y * y <= most {
        let square = y * y % MODULO;
        let fourth = square * square % MODULO;
        let before = sums[sums.len() - 1];
        let powers = [square, fourth, fourth * square % MODULO];
        sums.push([0, 1, 2].map(|index| (before[index] + 2 * powers[index]) % MODULO));
        y += 1;
    }

    y -= 1;
    let mut total = 0;
    let mut x = 0;

    while x * x <= most {
        while x * x + y * y > most {
            y -= 1;
        }

        let x2 = x * x % MODULO;
        let x4 = x2 * x2 % MODULO;
        let x6 = x4 * x2 % MODULO;
        let count = 2 * y + 1;
        let [y2, y4, y6] = sums[y as usize];
        let first = (x2 * count + y2) % MODULO;
        let second = (x4 * count + 2 * (x2 * y2 % MODULO) + y4) % MODULO;
        let third = (x6 * count + 3 * (x4 * y2 % MODULO) + 3 * (x2 * y4 % MODULO) + y6) % MODULO;
        let lines = times(times(last + 1, second - first + MODULO), HALF);
        let cubes = times(2 * third + 3 * (MODULO - second) + first, sixth);
        let own = (base % MODULO * count - lines + cubes + MODULO) % MODULO;
        total = (total + if x == 0 { own } else { 2 * own }) % MODULO;
        x += 1;
    }

    println!("{total}");
}
