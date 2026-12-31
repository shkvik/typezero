use shared::read_triple;

const MASK: i64 = 0xffff_ffff;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

/// The ways to choose some of the bears modulo 2^32: the divisors are taken out before.
fn choices(bears: i64, taken: i64) -> i64 {
    let mut factors: Vec<i64> = (0..taken).map(|index| bears - index).collect();

    for divisor in 2..=taken {
        let mut rest = divisor;

        for factor in &mut factors {
            let shared = common(*factor, rest);
            *factor /= shared;
            rest /= shared;
        }
    }

    factors.iter().fold(1, |value, factor| value * factor & MASK)
}

fn main() {
    let (bears, places, scenarios) = read_triple();
    let ways: Vec<i64> = (0..=places.min(bears - 1)).map(|taken| choices(bears, taken)).collect();
    let mut answer = 0;

    for nights in 1..=scenarios {
        let barrels = ways.iter().rev().fold(0, |barrels, own| barrels * nights + own & MASK);
        answer ^= barrels * nights & MASK;
    }

    println!("{answer}");
}
