use shared::{read_int, Series};

const MODULO: i64 = 998_244_353;

fn main() {
    let vertices = read_int();
    let whole = (vertices as usize + 1).next_power_of_two();
    let field = Series::new(2 * whole, MODULO);
    // Newton's method for the series C with exp(C) = 2C + 1 - x: each step doubles the known terms.
    let mut known = vec![0, 1];
    let mut size = 4;

    while size <= whole {
        known.resize(size, 0);
        let grown = field.exponent(&known, size);
        let mut over: Vec<i64> = known.iter().zip(&grown).map(|(value, grown)| 2 * value - grown).collect();
        let mut under: Vec<i64> = grown.iter().map(|value| (MODULO - value) % MODULO).collect();
        over[0] += 1;
        over[1] -= 1;
        under[0] = 1;

        for value in &mut over {
            *value = value.rem_euclid(MODULO);
        }

        let step = field.product(&over, &field.inverse(&under, size), size);

        for (value, step) in known.iter_mut().zip(step) {
            *value = (*value - step + MODULO) % MODULO;
        }

        size *= 2;
    }

    let answer =
        (2..=vertices).fold(2 * known[vertices as usize] % MODULO, |all, index| all * index % MODULO);
    println!("{}", (answer - 2 + MODULO) % MODULO);
}
