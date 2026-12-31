use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (a, b) = (2 * numbers[0], 2 * numbers[1]);
    let (x1, y1, x2, y2) = (numbers[2], numbers[3], numbers[4], numbers[5]);
    let sums = ((x1 + y1).div_euclid(a) - (x2 + y2).div_euclid(a)).abs();
    let differences = ((x1 - y1).div_euclid(b) - (x2 - y2).div_euclid(b)).abs();
    println!("{}", sums.max(differences));
}
