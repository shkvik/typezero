use shared::{read_ints, read_triple};

fn destroyed(balls: &[i64], place: usize, color: i64) -> usize {
    let mut row = balls.to_vec();
    row.insert(place, color);
    let mut from = 0;

    while from < row.len() {
        let length = row[from..].iter().take_while(|ball| **ball == row[from]).count();

        if length >= 3 {
            row.drain(from..from + length);
            from = 0;
        } else {
            from += length;
        }
    }

    balls.len().saturating_sub(row.len())
}

fn main() {
    let (_, _, color) = read_triple();
    let balls = read_ints();
    println!("{}", (0..=balls.len()).map(|place| destroyed(&balls, place, color)).max().unwrap());
}
