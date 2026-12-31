use shared::read_pair;

fn main() {
    let (houses, house) = read_pair();
    println!("{}", if house % 2 == 1 { (house + 1) / 2 } else { (houses - house) / 2 + 1 });
}
