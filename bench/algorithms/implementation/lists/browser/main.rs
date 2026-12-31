use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (tabs, cursor, left, right) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let to_left = (cursor - left).abs();
    let to_right = (cursor - right).abs();
    let seconds = match (left == 1, right == tabs) {
        (true, true) => 0,
        (true, false) => to_right + 1,
        (false, true) => to_left + 1,
        _ => to_left.min(to_right) + right - left + 2,
    };

    println!("{seconds}");
}
