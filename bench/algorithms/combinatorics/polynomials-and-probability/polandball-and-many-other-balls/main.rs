use shared::{read_pair, Series};

const MODULO: i64 = 998_244_353;

fn at_before(list: &[i64], place: usize) -> i64 {
    if place > 0 {
        list[place - 1]
    } else {
        0
    }
}

fn main() {
    let (balls, groups) = read_pair();
    let groups = groups as usize;
    let size = (groups + 1).next_power_of_two().max(2);
    let series = Series::new(2 * size, MODULO);
    // The ways for so many balls and for one ball less, by the number of groups.
    let mut now = vec![0; size];
    let mut before = vec![0; size];
    now[0] = 1;
    now[1] = 1;
    before[0] = 1;

    for bit in (0..balls.ilog2()).rev() {
        let square = series.product(&now, &now, size);
        let old = series.product(&before, &before, size);
        let both = series.product(&now, &before, size);
        now = (0..size).map(|place| (square[place] + at_before(&old, place)) % MODULO).collect();
        before = (0..size)
            .map(|place| (2 * both[place] - old[place] - at_before(&old, place) + 2 * MODULO) % MODULO)
            .collect();
        if balls >> bit & 1 == 1 {
            let next = (0..size)
                .map(|place| (now[place] + at_before(&now, place) + at_before(&before, place)) % MODULO)
                .collect();
            before = now;
            now = next;
        }
    }

    let texts: Vec<String> = now[1..=groups].iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
