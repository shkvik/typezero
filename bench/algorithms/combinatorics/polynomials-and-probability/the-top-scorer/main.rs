use shared::{power, read_triple, Factorials};

const MODULO: i64 = 998_244_353;

/// The ways to give a total to some players so that everyone is below the bound.
fn below(factorials: &Factorials, total: i64, count: i64, bound: i64) -> i64 {
    if count == 0 {
        return (total == 0) as i64;
    }

    let mut ways = 0;

    for over in (0..=count).take_while(|over| over * bound <= total) {
        let left = total - over * bound + count - 1;
        let term = factorials.choose(count, over) * factorials.choose(left, count - 1) % MODULO;
        ways += if over % 2 == 0 { term } else { MODULO - term };
    }

    ways % MODULO
}

fn main() {
    let (players, sum, least) = read_triple();
    let factorials = Factorials::new(sum + players + 1, MODULO);
    let mut wins = 0;

    for score in least..=sum {
        for top in (1..=players).take_while(|top| top * score <= sum) {
            let ways = below(&factorials, sum - top * score, players - top, score);
            let teams = factorials.choose(players - 1, top - 1);
            wins = (wins + ways * (teams * power(top, MODULO - 2, MODULO) % MODULO)) % MODULO;
        }
    }

    let all = factorials.choose(sum - least + players - 1, players - 1);
    println!("{}", wins * power(all, MODULO - 2, MODULO) % MODULO);
}
