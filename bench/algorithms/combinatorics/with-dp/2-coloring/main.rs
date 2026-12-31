use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (rows, columns) = read_pair();
    let factorials = Factorials::new(rows + columns + 5, MODULO);
    let tips = |height: i64, end: i64| {
        let left = factorials.choose(end + height - 1, height);
        left * factorials.choose(columns - end + height - 1, height - 1) % MODULO
    };

    let part = |width: i64, height: i64| {
        let own = factorials.choose(width + height - 1, height);
        own * factorials.choose(width + rows - height - 1, rows - height - 1) % MODULO
    };

    let mut total = 0;

    for height in 1..rows {
        let mut sum = 0;

        for start in 2..=columns {
            sum = (sum + tips(height, start - 1)) % MODULO;
            total = (total + sum * tips(rows - height, columns - start + 1)) % MODULO;
        }
    }

    for border in 1..columns {
        let mut sum = 0;

        for height in 2..rows {
            sum = (sum + part(columns - border, rows - height + 1)) % MODULO;
            total = (total + part(border, height) * sum) % MODULO;
        }
    }

    println!("{}", 2 * total % MODULO);
}
