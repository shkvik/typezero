use shared::{power, read_pair, Series};

const MODULO: i64 = 998_244_353;

fn main() {
    let (length, limit) = read_pair();
    let size = (length as usize + 2).next_power_of_two();
    let mut under = vec![1, (MODULO - (limit + 1) / 2 % MODULO) % MODULO];

    for degree in 0..=length - 2 {
        let all = (limit + degree) / 2;
        let top = (all + 1) % MODULO * (all - degree).rem_euclid(MODULO) % MODULO;
        let ratio = top * power((degree + 1) * (degree + 2), MODULO - 2, MODULO) % MODULO;
        under.push((MODULO - under[degree as usize]) * ratio % MODULO);
    }

    let over: Vec<i64> =
        (0..).zip(&under).map(|(degree, value)| (MODULO - value) * degree % MODULO).collect();
    let series = Series::new(2 * size, MODULO);
    println!("{}", series.product(&over, &series.inverse(&under, size), size)[length as usize]);
}
