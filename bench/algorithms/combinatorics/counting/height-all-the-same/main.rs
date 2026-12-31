use shared::{power, read_ints};

const MODULO: i64 = 998_244_353;

fn main() {
    let numbers = read_ints();
    let cells = numbers[0] * numbers[1];
    let heights = numbers[3] - numbers[2] + 1;
    let all = power(heights, cells, MODULO);
    let even = (all + heights % 2) * ((MODULO + 1) / 2) % MODULO;
    println!("{}", if cells % 2 == 1 { all } else { even });
}
