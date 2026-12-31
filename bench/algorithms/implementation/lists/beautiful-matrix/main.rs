use shared::read_ints;

fn main() {
    for row in 0..5i64 {
        if let Some(place) = read_ints().iter().position(|value| *value == 1) {
            println!("{}", (row - 2).abs() + (place as i64 - 2).abs());
        }
    }
}
