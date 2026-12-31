use shared::read_pair;

fn main() {
    let (count, humps) = read_pair();
    let humps = humps as usize;
    // The camels by the last height and the number of humps, going up or down at the end.
    let mut up = vec![vec![0; humps + 2]; 5];
    let mut down = up.clone();

    for second in 2..5 {
        up[second][1] = second as i64 - 1;
    }

    for _ in 3..=count {
        let mut next_up = vec![vec![0; humps + 2]; 5];
        let mut next_down = next_up.clone();

        for before in 1..5 {
            for height in 1..5 {
                for hump in 1..=humps {
                    if height > before {
                        next_up[height][hump] += up[before][hump];
                        next_up[height][hump + 1] += down[before][hump];
                    } else if height < before {
                        next_down[height][hump] += up[before][hump] + down[before][hump];
                    }
                }
            }
        }

        up = next_up;
        down = next_down;
    }

    println!("{}", down.iter().map(|row| row[humps]).sum::<i64>());
}
