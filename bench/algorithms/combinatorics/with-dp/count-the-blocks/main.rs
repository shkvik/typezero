use shared::read_int;

const MODULO: i64 = 998_244_353;

fn main() {
    let digits = read_int() as usize;
    let mut powers = vec![1];

    for index in 0..digits {
        powers.push(powers[index] * 10 % MODULO);
    }

    let mut blocks = Vec::new();

    for free in (1..digits).rev() {
        let inner = if free > 1 { (free as i64 - 1) * 810 * powers[free - 2] } else { 0 };
        blocks.push(((180 * powers[free - 1] + inner) % MODULO).to_string());
    }

    blocks.push("10".to_string());
    println!("{}", blocks.join(" "));
}
