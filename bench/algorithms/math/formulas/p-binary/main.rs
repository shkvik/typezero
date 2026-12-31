use shared::read_pair;

fn main() {
    let (number, shift) = read_pair();
    let fewest = (1..=100).find(|count| {
        let rest = number - count * shift;
        rest >= *count && rest.count_ones() as i64 <= *count
    });

    println!("{}", fewest.unwrap_or(-1));
}
