use shared::read_int;

fn count(volume: i64) -> i64 {
    let mut ways = 0;

    for x in (2..).take_while(|x| x * x * x <= volume).filter(|x| volume % x == 0) {
        let rest = volume / x;
        let mut y = (rest as f64).sqrt() as i64 + 1;

        while y * y > rest {
            y -= 1;
        }

        while y >= x && rest / y < x + y {
            let z = rest / y;

            if rest % y == 0 && (x + y + z) % 2 == 0 {
                ways += [6, 3, 1][(x == y) as usize + (y == z) as usize];
            }

            y -= 1;
        }
    }

    ways
}

fn main() {
    let missing = read_int();
    println!("{}", if missing % 3 == 0 { count(missing / 3) } else { 0 });
}
