use shared::read_triple;

fn main() {
    let (rows, columns, area) = read_triple();
    let mut total = 0;

    for a in 0..(rows + 1) / 2 {
        for b in 0..(columns + 1) / 2 {
            let whole = (2 * a + 1) * (2 * b + 1);

            if whole == area {
                let nested = 2 * (a + 1) * (b + 1) - 1;
                total += nested * (rows - 2 * a) * (columns - 2 * b);
            }
            if whole >= area {
                break;
            }

            for c in 0..a {
                let step = 2 * (2 * c + 1);
                let d = b + (area - whole) / step;

                if (area - whole) % step == 0 && 2 * d < columns {
                    total += 2 * (rows - 2 * a) * (columns - 2 * d);
                }
            }
        }
    }

    println!("{total}");
}
