use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn squared(values: &[i64]) -> Vec<i64> {
    let mut result = vec![0; values.len() * 2 - 1];

    for (first, value) in values.iter().enumerate() {
        for (second, other) in values.iter().enumerate() {
            result[first + second] = (result[first + second] + value * other) % MODULO;
        }
    }

    result
}

fn main() {
    let (suit, memory) = read_pair();
    let cards = 4 * suit;
    let factorials = Factorials::new(cards, MODULO);
    let mut smallest = vec![0; cards as usize + 1];

    for least in 1..=suit {
        let choices: Vec<i64> = (least..=suit).map(|taken| factorials.choose(suit, taken)).collect();

        for (extra, ways) in squared(&squared(&choices)).iter().enumerate() {
            smallest[4 * least as usize + extra] += ways;
        }
    }

    let mut total = 0;

    for known in 0..=memory.min(cards - 1) {
        let inverse = power(factorials.choose(cards, known), MODULO - 2, MODULO);
        let expected = smallest[known as usize] % MODULO * inverse % MODULO;
        let chance = (suit - expected + MODULO) * power(cards - known, MODULO - 2, MODULO) % MODULO;
        let times = if known == memory { cards - memory } else { 1 };
        total = (total + chance * times) % MODULO;
    }

    println!("{total}");
}
