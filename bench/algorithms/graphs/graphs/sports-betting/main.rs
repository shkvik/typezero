use shared::{power, read_int, read_ints};

const MODULO: i64 = 1_000_000_007;

/// The chance of each team to win against all the teams of each set.
fn chances(strengths: &[i64]) -> Vec<Vec<i64>> {
    let all = 1usize << strengths.len();
    strengths
        .iter()
        .map(|own| {
            let mut row = vec![1; all];

            for mask in 1..all {
                let last = mask.trailing_zeros() as usize;
                let rest = mask & (mask - 1);
                row[mask] = if rest == 0 {
                    own * power(own + strengths[last], MODULO - 2, MODULO) % MODULO
                } else {
                    row[1 << last] * row[rest] % MODULO
                };
            }

            row
        })
        .collect()
}

fn beats(wins: &[Vec<i64>], winners: usize, losers: usize) -> i64 {
    let mut chance = 1;

    for (team, row) in wins.iter().enumerate() {
        if winners >> team & 1 == 1 {
            chance = chance * row[losers] % MODULO;
        }
    }

    chance
}

fn main() {
    read_int();
    let wins = chances(&read_ints());
    let all = 1usize << wins.len();
    let mut strong = vec![0; all];
    let mut expected = 0;

    for mask in 1..all {
        let mut weak = 0;
        let mut part = (mask - 1) & mask;

        while part > 0 {
            weak = (weak + strong[part] * beats(&wins, part, mask ^ part)) % MODULO;
            part = (part - 1) & mask;
        }

        strong[mask] = (MODULO + 1 - weak) % MODULO;
        let chance = strong[mask] * beats(&wins, mask, all - 1 - mask) % MODULO;
        expected = (expected + chance * mask.count_ones() as i64) % MODULO;
    }

    println!("{expected}");
}
