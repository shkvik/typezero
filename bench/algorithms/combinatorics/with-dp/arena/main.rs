use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (heroes, health) = read_pair();
    let factorials = Factorials::new(heroes, MODULO);
    let width = health as usize + 1;
    let mut ways = vec![vec![1; width], vec![0; width]];

    for alive in 2..=heroes {
        let hits = alive - 1;
        let deaths: Vec<i64> = (0..=alive)
            .map(|left| factorials.choose(alive, left) * power(hits, alive - left, MODULO) % MODULO)
            .collect();
        let mut row = vec![0; width];

        for most in 1..=health {
            if most <= hits {
                row[most as usize] = power(most, alive, MODULO);
                continue;
            }

            let before = (most - hits) as usize;
            let sum =
                ways.iter().zip(&deaths).fold(0, |sum, (own, death)| (sum + own[before] * death) % MODULO);
            row[most as usize] = (sum + row[before]) % MODULO;
        }

        ways.push(row);
    }

    println!("{}", ways[heroes as usize][health as usize]);
}
