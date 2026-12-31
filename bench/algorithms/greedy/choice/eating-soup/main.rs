use shared::read_pair;

fn main() {
    let (cats, left) = read_pair();
    println!("{}", if left == 0 { 1 } else { left.min(cats - left) });
}
