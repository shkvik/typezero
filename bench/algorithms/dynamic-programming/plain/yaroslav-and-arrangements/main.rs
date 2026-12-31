use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, values, most) = read_triple();
    let (size, most) = (size as usize, most as usize);
    let mut choose = vec![vec![0; size + 1]; size + 1];

    for row in 0..=size {
        choose[row][0] = 1;

        for taken in 1..=row {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]).min(most + 1);
        }
    }

    let slots_most = size / 2 + 1;
    let empty = vec![vec![vec![0; most + 1]; slots_most + 1]; size + 1];
    // The ways by the numbers that are used, by the free places between them and by the number of arrangements.
    let mut ways = empty.clone();

    for count in 1..=size / 2 {
        ways[count][count][1] = 1;
    }

    let mut total = 0;

    for level in 1..values {
        let mut next = empty.clone();
        let mut is_empty = true;

        for used in 1..=size {
            for slots in 1..=slots_most.min(size - used) {
                for orders in 1..=most {
                    let count = ways[used][slots][orders];

                    if count == 0 {
                        continue;
                    }

                    for added in slots..=size - used {
                        let product = orders * choose[added - 1][slots - 1];
                        let left = added - slots;

                        if product > most || left > slots_most {
                            break;
                        }
                        if left == 0 {
                            total = (total + count * (values - level)) % MODULO;
                            continue;
                        }

                        let cell = &mut next[used + added][left][product];
                        *cell = (*cell + count) % MODULO;
                        is_empty = false;
                    }
                }
            }
        }
        if is_empty {
            break;
        }

        ways = next;
    }

    println!("{total}");
}
