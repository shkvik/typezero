use shared::read_int;

/// The most blocks and the largest volume with them, if the volume is not above the given one.
fn build(most: i64) -> (i64, i64) {
    if most == 0 {
        return (0, 0);
    }

    let mut side = 1.max((most as f64).cbrt() as i64 - 1);

    while (side + 1).pow(3) <= most {
        side += 1;
    }

    let with = |side: i64, rest: i64| {
        let (blocks, volume) = build(rest);
        (blocks + 1, volume + side.pow(3))
    };

    let first = with(side, most - side.pow(3));

    if side == 1 {
        first
    } else {
        first.max(with(side - 1, side.pow(3) - 1 - (side - 1).pow(3)))
    }
}

fn main() {
    let (blocks, volume) = build(read_int());
    println!("{blocks} {volume}");
}
