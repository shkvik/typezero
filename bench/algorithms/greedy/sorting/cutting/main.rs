use shared::{read_ints, read_pair};

fn main() {
    let (_, mut left) = read_pair();
    let numbers = read_ints();
    let mut prices = Vec::new();
    let mut balance = 0;

    for pair in numbers.windows(2) {
        balance += if pair[0] % 2 == 0 { 1 } else { -1 };

        if balance == 0 {
            prices.push((pair[0] - pair[1]).abs());
        }
    }

    prices.sort();
    let mut cuts = 0;

    for price in prices {
        if price > left {
            break;
        }

        left -= price;
        cuts += 1;
    }

    println!("{cuts}");
}
