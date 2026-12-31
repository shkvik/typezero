use shared::read_pair;

fn main() {
    let (mut left, needed) = read_pair();
    let mut hours = 0;

    while left >= needed {
        hours += needed;
        left -= needed - 1;
    }

    println!("{}", hours + left);
}
