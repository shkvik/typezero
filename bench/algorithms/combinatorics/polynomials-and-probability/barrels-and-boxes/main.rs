use shared::{power, read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (food, wine, height) = read_triple();

    if wine == 0 {
        println!("1");

        return;
    }

    let factorials = Factorials::new(food + wine + 1, MODULO);
    let good: i64 = (1..=food + 1)
        .take_while(|stacks| wine > stacks * height)
        .map(|stacks| {
            let places = factorials.choose(food + 1, stacks);
            places * factorials.choose(wine - stacks * height - 1, stacks - 1) % MODULO
        })
        .sum();
    let all = factorials.choose(food + wine, wine);
    println!("{}", good % MODULO * power(all, MODULO - 2, MODULO) % MODULO);
}
