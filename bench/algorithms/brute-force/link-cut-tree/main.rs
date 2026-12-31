use shared::read_triple;

fn main() {
    let (from, to, base) = read_triple();
    let mut powers = Vec::new();
    let mut power = 1;

    loop {
        if power >= from {
            powers.push(power.to_string());
        }
        if power > to / base {
            break;
        }

        power *= base;
    }

    println!("{}", if powers.is_empty() { String::from("-1") } else { powers.join(" ") });
}
