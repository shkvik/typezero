use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (a, b, c) = (numbers[0], numbers[1], numbers[2]);
    let (d, e, f) = (numbers[3], numbers[4], numbers[5]);
    let has_lead = b > 0 && (a == 0 || b * d * f > a * c * e);
    println!("{}", if d > 0 && (c == 0 || has_lead) { "Ron" } else { "Hermione" });
}
