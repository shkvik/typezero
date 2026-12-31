use shared::read_int;

fn main() {
    let floor = read_int();
    let climbed = (1..).find(|climbed| (floor + climbed).to_string().contains('8'));
    println!("{}", climbed.unwrap());
}
