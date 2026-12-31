use shared::read_int;

fn main() {
    let angle = read_int().rem_euclid(360);
    println!("{}", if angle == 315 { 0 } else { (angle + 44) / 90 % 4 });
}
