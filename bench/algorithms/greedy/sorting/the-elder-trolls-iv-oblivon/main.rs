use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let mut sides = [numbers[0], numbers[1], numbers[2]];
    let strokes = numbers[3];
    sides.sort();
    let first = (strokes / 3).min(sides[0] - 1);
    let second = ((strokes - first) / 2).min(sides[1] - 1);
    let third = (strokes - first - second).min(sides[2] - 1);
    println!("{}", (first + 1) * (second + 1) * (third + 1));
}
