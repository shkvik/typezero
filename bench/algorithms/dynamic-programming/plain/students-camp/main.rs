use shared::{power, read_int, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (rows, columns) = read_pair();
    let (a, b) = read_pair();
    let days = read_int();
    let chance = a * power(b, MODULO - 2, MODULO) % MODULO;
    let rest = (1 - chance + MODULO) % MODULO;
    let factorials = Factorials::new(days, MODULO);
    let columns = columns as usize;
    // The chances to lose so many squares from one side, and their sums.
    let mut lost = Vec::new();
    let mut sums = vec![0];

    for count in 0..columns as i64 {
        let hit = factorials.choose(days, count) * power(chance, count, MODULO) % MODULO;
        let own = if count <= days { hit * power(rest, days - count, MODULO) % MODULO } else { 0 };
        sums.push((sums[count as usize] + own) % MODULO);
        lost.push(own);
    }

    // The chances that the last row ends not later than each column.
    let mut before = vec![0; columns + 1];
    before[columns] = 1;

    for _ in 0..rows {
        let mut now = vec![0];
        let mut cut = 0;

        for right in 1..=columns {
            cut = (cut + lost[right - 1] * before[right - 1]) % MODULO;
            let near = before[columns] - before[columns - right] + MODULO;
            let inside = (near % MODULO * sums[right] - cut + MODULO) % MODULO;
            now.push((now[right - 1] + lost[columns - right] * inside) % MODULO);
        }

        before = now;
    }

    println!("{}", before[columns]);
}
