use shared::read_int;

fn main() {
    let product = read_int() - 1;
    let mut x = 1;

    while x * x < product {
        let rest = product / x - x - 1;

        if product % x == 0 && rest > 0 && rest % 2 == 0 {
            println!("{x} {}", rest / 2);

            return;
        }

        x += 1;
    }

    println!("NO");
}
