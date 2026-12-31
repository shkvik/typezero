use shared::read_pair;

fn main() {
    let (base, mass) = read_pair();
    let mut left = mass;

    while left > 0 {
        let rest = left % base;

        if rest > 1 && rest < base - 1 {
            println!("NO");

            return;
        }

        left = if rest <= 1 { left / base } else { left / base + 1 };
    }

    println!("YES");
}
