use shared::read_pair;

fn main() {
    let (x, y) = read_pair();
    let squared = x * x + y * y;
    let radius = (0i64..).find(|radius| (radius + 1) * (radius + 1) > squared).unwrap();
    let is_black = radius * radius == squared || (x * y > 0) == (radius % 2 == 0);
    println!("{}", if is_black { "black" } else { "white" });
}
