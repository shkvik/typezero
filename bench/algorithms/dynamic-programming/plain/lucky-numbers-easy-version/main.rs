use shared::{read_int, read_ints};

const NEVER: i64 = -1_000_000_000_000_000_000;

/// The fortune of the last number, which gets all the rest.
fn fortune(value: usize, prices: &[i64]) -> i64 {
    let mut left = value;
    let mut total = 0;

    for price in prices {
        if left % 10 % 3 == 0 {
            total += (left % 10 / 3) as i64 * price;
        }

        left /= 10;
    }

    total
}

fn main() {
    let count = read_int() as usize;
    let prices = read_ints();
    read_int();
    let sum = read_int() as usize;
    let mut best = vec![NEVER; sum + 1];
    let mut weight = 3;
    best[0] = 0;

    for price in &prices {
        let mut left = (3 * (count - 1)).min(sum / weight);
        let mut taken = 1;

        while left > 0 {
            let items = taken.min(left);

            for place in (items * weight..=sum).rev() {
                best[place] = best[place].max(best[place - items * weight] + items as i64 * price);
            }

            left -= items;
            taken *= 2;
        }

        weight *= 10;
    }

    println!("{}", (0..=sum).map(|place| best[place] + fortune(sum - place, &prices)).max().unwrap());
}
