use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let across = (numbers[2] - numbers[4]).abs();
    let down = (numbers[3] - numbers[5]).abs();
    let is_far = across > 4 || down > 4 || across + down >= 7;
    println!("{}", if is_far { "Second" } else { "First" });
}
