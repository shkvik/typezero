use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (x, y) = (numbers[1] - numbers[3], numbers[2] - numbers[4]);
    let is_far = |steps: &i64| 4 * numbers[0] * numbers[0] * steps * steps < x * x + y * y;
    println!("{}", (0..).take_while(is_far).count());
}
