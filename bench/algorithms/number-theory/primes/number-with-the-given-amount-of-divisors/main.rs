use shared::read_int;

const PRIMES: [i64; 15] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47];
const MOST: i64 = 1_000_000_000_000_000_000;

fn smallest(index: usize, value: i64, wanted: i64, most: i64) -> i64 {
    if wanted == 1 {
        return value;
    }

    let Some(prime) = PRIMES.get(index) else {
        return MOST;
    };

    let mut best = MOST;
    let mut next = value;

    for count in 1..=most {
        if next > MOST / prime {
            break;
        }

        next *= prime;

        if wanted % (count + 1) == 0 {
            best = best.min(smallest(index + 1, next, wanted / (count + 1), count));
        }
    }

    best
}

fn main() {
    println!("{}", smallest(0, 1, read_int(), 60));
}
