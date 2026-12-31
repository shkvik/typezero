use shared::read_pair;

fn main() {
    let (adults, kids) = read_pair();

    if adults == 0 && kids > 0 {
        println!("Impossible");
    } else {
        println!("{} {}", adults.max(kids), adults + (kids - 1).max(0));
    }
}
