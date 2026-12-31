use shared::read_text;

fn main() {
    let place = read_text();
    let (row, seat) = place.split_at(place.len() - 1);
    let row = row.parse::<i64>().unwrap() - 1;
    let seat = "fedabc".find(seat).unwrap() as i64 + 1;
    println!("{}", row / 4 * 16 + row % 2 * 7 + seat);
}
