use shared::read_pair;

fn main() {
    let (price, lowered) = read_pair();
    let mut best = price;

    for nines in (1..=18).map(|power| 10i64.pow(power)) {
        let candidate = (price + 1) / nines * nines - 1;

        if candidate < price - lowered || candidate < 0 {
            break;
        }

        best = candidate;
    }

    println!("{best}");
}
