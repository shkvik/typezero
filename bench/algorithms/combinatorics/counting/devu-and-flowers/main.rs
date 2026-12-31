use shared::{power, read_ints, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (boxes, wanted) = read_pair();
    let flowers = read_ints();
    let share = (1..boxes).fold(1, |share, index| share * power(index, MODULO - 2, MODULO) % MODULO);
    let mut ways = 0;

    for mask in 0..1 << boxes {
        let mut left = wanted;
        let mut own = share;

        for (index, count) in flowers.iter().enumerate() {
            if mask >> index & 1 == 1 {
                left -= count + 1;
                own = -own;
            }
        }
        if left < 0 {
            continue;
        }

        for index in 1..boxes {
            own = own * ((left + index) % MODULO) % MODULO;
        }

        ways += own;
    }

    println!("{}", ways.rem_euclid(MODULO));
}
