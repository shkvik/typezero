use shared::{read_ints, read_pair};

fn trade(sums: &[i64], justice: i64) -> (i64, i64) {
    let mut price = 0;
    let mut days = 0;

    loop {
        // The most expensive set that can be had for the one of today.
        let place = sums.partition_point(|sum| *sum <= price + justice);

        if sums[place - 1] == price {
            return (price, days);
        }

        price = sums[place - 1];
        days += 1;
    }
}

fn main() {
    let (_, justice) = read_pair();
    let mut reachable = vec![true];

    for price in read_ints() {
        let mut next = reachable.clone();
        next.resize(reachable.len() + price as usize, false);

        for (sum, own) in reachable.iter().enumerate() {
            next[sum + price as usize] |= own;
        }

        reachable = next;
    }

    let sums: Vec<i64> = (0..).zip(&reachable).filter(|(_, own)| **own).map(|(sum, _)| sum).collect();
    let (price, days) = trade(&sums, justice);
    println!("{price} {days}");
}
