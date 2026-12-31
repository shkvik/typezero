use shared::{power, read_int, read_pair};

const MODULO: i64 = 998_244_353;

fn main() {
    let count = read_int() as usize;
    let (a, b) = read_pair();
    let chance = a * power(b, MODULO - 2, MODULO) % MODULO;
    let rest = (MODULO + 1 - chance) % MODULO;
    let mut wins = vec![1];
    let mut losses = vec![1];

    for index in 0..count {
        wins.push(wins[index] * chance % MODULO);
        losses.push(losses[index] * rest % MODULO);
    }

    // The chance that some players of a size are weaker than all the others.
    let mut above = vec![0; count + 1];
    let mut strong = vec![1];
    let mut games = vec![0];
    above[0] = 1;

    for size in 1..=count {
        let mut next = vec![0; count + 1];
        next[0] = 1;

        for top in 1..=size {
            next[top] = (above[top] * wins[top] + above[top - 1] * losses[size - top]) % MODULO;
        }

        above = next;
        let (mut weak, mut sum) = (0, 0);

        for top in 1..size {
            let share = strong[top] * above[top] % MODULO;
            let played = (top * (size - top) + top * (top - 1) / 2) as i64;
            weak = (weak + share) % MODULO;
            sum = (sum + share * ((played + games[top] + games[size - top]) % MODULO)) % MODULO;
        }

        let whole = (MODULO + 1 - weak) % MODULO;
        let all = (size * (size - 1) / 2) as i64;
        strong.push(whole);
        games.push(if size == 1 {
            0
        } else {
            (sum + whole * all) % MODULO * power(weak, MODULO - 2, MODULO) % MODULO
        });
    }

    println!("{}", games[count]);
}
