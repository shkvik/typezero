use shared::read_pair;
use std::cmp::Ordering;

fn main() {
    let (a, b) = read_pair();
    let (mut to_dasha, mut to_masha) = (0, 0);
    let (mut first, mut second) = (a, b);
    let mut time = 0;

    loop {
        let next = first.min(second);

        if first < second || (first == second && a > b) {
            to_dasha += next - time;
        } else {
            to_masha += next - time;
        }
        if first == second {
            break;
        }

        time = next;

        if first == next {
            first += a;
        } else {
            second += b;
        }
    }

    let result = match to_dasha.cmp(&to_masha) {
        Ordering::Less => "Masha",
        Ordering::Equal => "Equal",
        Ordering::Greater => "Dasha",
    };

    println!("{result}");
}
