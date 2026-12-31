use shared::read_triple;

fn main() {
    let (mut left, first, second) = read_triple();
    let mut one = first - 1;
    let mut other = second - 1;
    let mut round = 0;

    while one != other {
        one /= 2;
        other /= 2;
        left /= 2;
        round += 1;
    }
    if left == 1 {
        println!("Final!");
    } else {
        println!("{round}");
    }
}
