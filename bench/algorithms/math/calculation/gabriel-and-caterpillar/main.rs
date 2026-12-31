use shared::read_pair;

fn main() {
    let (start, apple) = read_pair();
    let (up, down) = read_pair();
    let left = apple - start - 8 * up;

    if left <= 0 {
        println!("0");
    } else if up <= down {
        println!("-1");
    } else {
        let day = 12 * (up - down);
        println!("{}", (left + day - 1) / day);
    }
}
