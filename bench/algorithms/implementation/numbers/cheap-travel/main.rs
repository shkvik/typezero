use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (rides, pack, single, special) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mixed = rides / pack * special + special.min(rides % pack * single);
    println!("{}", mixed.min(rides * single));
}
