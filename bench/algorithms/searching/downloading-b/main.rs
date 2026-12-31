use shared::read_triple;

#[derive(Clone, Copy)]
struct Pack {
    size: i64,
    pace: i64,
    price: i64,
}

fn read_pack() -> Pack {
    let (size, pace, price) = read_triple();
    Pack { size, pace, price }
}

fn cheapest(bytes: i64, time: i64, pace: i64, first: Pack, second: Pack) -> Option<i64> {
    let mut best: Option<i64> = None;

    for count in 0.. {
        let loaded = bytes.min(count * first.size);
        let left = bytes - loaded;
        let rest = time - loaded * first.pace;
        let paid = count * first.price;

        if rest < 0 {
            break;
        }

        let mut check = |cost: i64| best = Some(best.map_or(cost, |best| best.min(cost)));
        let gain = pace - second.pace;

        if left * pace <= rest {
            check(paid);
        } else if gain > 0 {
            let needed = (left * pace - rest + gain - 1) / gain;

            if needed <= left {
                check(paid + (needed + second.size - 1) / second.size * second.price);
            }
        }
        if left == 0 {
            break;
        }
    }

    best
}

fn main() {
    let (bytes, time, pace) = read_triple();
    let one = read_pack();
    let other = read_pack();
    let costs = [cheapest(bytes, time, pace, one, other), cheapest(bytes, time, pace, other, one)];
    println!("{}", costs.iter().flatten().min().unwrap_or(&-1));
}
