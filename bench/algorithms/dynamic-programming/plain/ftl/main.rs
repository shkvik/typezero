use shared::read_pair;

const NEVER: i64 = 9_000_000_000_000_000_000;

fn main() {
    let lasers = [read_pair(), read_pair()];
    let (health, shield) = read_pair();
    let length = health as usize;
    // The earliest time to have such damage right after shooting from both of the lasers.
    let mut best = vec![NEVER; length + 1];
    let mut answer = NEVER;
    best[0] = 0;

    for damage in 0..health {
        let start = best[damage as usize];

        if start == NEVER {
            continue;
        }

        for ((power, reload), (other_power, other_reload)) in [(lasers[0], lasers[1]), (lasers[1], lasers[0])]
        {
            for shots in 1..=health - damage {
                let time = shots * reload;
                let others = health.min(time / other_reload);
                let single = damage + shots * (power - shield) + others * (other_power - shield);

                if others > 0 {
                    let together = health.min(single + shield) as usize;
                    best[together] = best[together].min(start + time);
                }
                if single >= health {
                    answer = answer.min(start + time);
                    break;
                }
            }
        }
    }

    println!("{}", answer.min(best[length]));
}
