use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (xp, yp, xv, yv) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let is_first = xp + yp <= xv.max(yv) || xp <= xv && yp <= yv;
    println!("{}", if is_first { "Polycarp" } else { "Vasiliy" });
}
