use shared::{power, read_pair, Factorials, Series};

const MODULO: i64 = 998_244_353;

fn main() {
    let (length, degree) = read_pair();
    let factorials = Factorials::new(degree, MODULO);
    let size = (degree as usize + 1).next_power_of_two();
    let mut signs = Vec::new();
    let mut powers = Vec::new();

    for index in 0..=degree {
        let share = power(factorials.of(index), MODULO - 2, MODULO);
        signs.push(if index % 2 == 0 { share } else { MODULO - share });
        powers.push(power(index, degree, MODULO) * share % MODULO);
    }

    let parts = Series::new(2 * size, MODULO).product(&signs, &powers, size);
    let mut falling = 1;
    let mut total = 0;

    for count in 1..=degree.min(length) {
        falling = falling * ((length - count + 1) % MODULO) % MODULO;
        let rest = power(length + 1, length - count, MODULO);
        total = (total + parts[count as usize] * falling % MODULO * rest) % MODULO;
    }

    println!("{total}");
}
