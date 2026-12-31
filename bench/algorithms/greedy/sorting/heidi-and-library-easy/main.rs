use shared::{read_ints, read_pair};

fn main() {
    let (_, capacity) = read_pair();
    let requests = read_ints();
    let mut shelf: Vec<i64> = Vec::new();
    let mut cost = 0;

    for (day, book) in requests.iter().enumerate() {
        if shelf.contains(book) {
            continue;
        }
        if shelf.len() as i64 == capacity {
            let next_use =
                |other: i64| requests[day..].iter().position(|own| *own == other).unwrap_or(requests.len());
            let farthest = (0..shelf.len()).max_by_key(|place| next_use(shelf[*place])).unwrap();
            shelf.swap_remove(farthest);
        }

        shelf.push(*book);
        cost += 1;
    }

    println!("{cost}");
}
