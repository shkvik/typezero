use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (all, friends) = (numbers[0], numbers[1]);
    let needed = numbers[2] + numbers[3];
    let each = (needed + friends - 1) / friends;
    println!("{}", if each > all / friends { -1 } else { each });
}
