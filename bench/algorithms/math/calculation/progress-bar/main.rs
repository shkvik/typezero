use shared::read_triple;

fn main() {
    let (squares, most, percent) = read_triple();
    let mut left = squares * most * percent / 100;

    for _ in 0..squares {
        let own = most.min(left);
        print!("{own} ");
        left -= own;
    }

    println!();
}
