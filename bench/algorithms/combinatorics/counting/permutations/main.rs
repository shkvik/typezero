use shared::{read_pair, read_text};

/// The least difference over all the orders of the digits that begin with the given one.
fn smallest(numbers: &[String], order: &mut Vec<usize>, size: usize) -> i64 {
    if order.len() == size {
        let turned = |number: &String| {
            let digits: String = order.iter().map(|place| number.as_bytes()[*place] as char).collect();
            digits.parse::<i64>().unwrap()
        };

        let values: Vec<i64> = numbers.iter().map(turned).collect();

        return values.iter().max().unwrap() - values.iter().min().unwrap();
    }

    let mut best = i64::MAX;

    for place in 0..size {
        if !order.contains(&place) {
            order.push(place);
            best = best.min(smallest(numbers, order, size));
            order.pop();
        }
    }

    best
}

fn main() {
    let (count, size) = read_pair();
    let numbers: Vec<String> = (0..count).map(|_| read_text().trim().to_string()).collect();
    println!("{}", smallest(&numbers, &mut Vec::new(), size as usize));
}
