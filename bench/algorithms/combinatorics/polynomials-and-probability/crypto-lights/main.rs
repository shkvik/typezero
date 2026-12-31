use shared::{power, read_int, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let factorials = Factorials::new(100_000, MODULO);

    for _ in 0..read_int() {
        let (lights, gap) = read_pair();
        let mut expected = 1;

        for lit in 1..=lights {
            let free = lights - (lit - 1) * (gap - 1);

            if free < lit {
                break;
            }

            let share = power(factorials.choose(lights, lit), MODULO - 2, MODULO);
            expected = (expected + factorials.choose(free, lit) * share) % MODULO;
        }

        println!("{expected}");
    }
}
