use shared::read_pair;

fn main() {
    let (x, y) = read_pair();
    let side = x.abs() + y.abs();
    let high = side * y.signum();

    if x > 0 {
        println!("0 {high} {side} 0");
    } else {
        println!("{} 0 0 {high}", -side);
    }
}
