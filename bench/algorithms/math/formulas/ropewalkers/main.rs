use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let mut places = [numbers[0], numbers[1], numbers[2]];
    let distance = numbers[3];
    places.sort();
    let missing: i64 = places.windows(2).map(|pair| (distance - (pair[1] - pair[0])).max(0)).sum();
    println!("{missing}");
}
