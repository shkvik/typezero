use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (steps, known, least, most) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let temperatures = read_ints();
    let is_inside = temperatures.iter().all(|own| (least..=most).contains(own));
    let missing = [least, most].iter().filter(|own| !temperatures.contains(own)).count() as i64;
    println!("{}", if is_inside && steps - known >= missing { "Correct" } else { "Incorrect" });
}
