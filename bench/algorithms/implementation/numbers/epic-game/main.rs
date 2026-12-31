use shared::read_triple;

fn common(one: i64, other: i64) -> i64 {
    if other == 0 {
        one
    } else {
        common(other, one % other)
    }
}

fn main() {
    let (a, b, mut left) = read_triple();
    let mut turn = 0;

    loop {
        let taken = common([a, b][turn], left);

        if taken > left {
            break;
        }

        left -= taken;
        turn = 1 - turn;
    }

    println!("{}", 1 - turn);
}
