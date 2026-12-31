use shared::{read_int, read_ints};

const FAR: u32 = 100;

fn main() {
    let size = read_int() as usize;
    let numbers = read_ints();
    // For each number the pairs of the earlier ones that give it.
    let pairs_of = |index: usize| {
        let mut masks = Vec::new();

        for one in 0..index {
            for other in one..index {
                if numbers[one] + numbers[other] == numbers[index] {
                    masks.push(1usize << one | 1 << other);
                }
            }
        }

        masks
    };

    // The fewest variables by the set of numbers that are kept.
    let mut costs = vec![FAR; 1 << size];
    costs[1] = 1;

    for step in 0..size - 1 {
        let bit = 1usize << step;
        let pairs = pairs_of(step + 1);

        for mask in bit..2 * bit {
            let cost = costs[mask];

            if cost == FAR || !pairs.iter().any(|pair| mask & pair == *pair) {
                continue;
            }

            let whole = mask | 2 * bit;
            costs[whole] = costs[whole].min(cost.max(mask.count_ones() + 1));
            let mut rest = mask;

            while rest > 0 {
                let less = whole ^ (rest & rest.wrapping_neg());
                costs[less] = costs[less].min(cost);
                rest &= rest - 1;
            }
        }
    }

    let best = costs[1 << (size - 1)..].iter().min().unwrap();
    println!("{}", if *best == FAR { -1 } else { *best as i64 });
}
