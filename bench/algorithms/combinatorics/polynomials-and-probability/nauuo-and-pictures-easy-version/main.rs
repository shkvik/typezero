use shared::{power, read_ints, read_pair};

const MODULO: i64 = 998_244_353;

fn main() {
    let (_, visits) = read_pair();
    let likes = read_ints();
    let weights = read_ints();
    let total = |like: i64| {
        likes.iter().zip(&weights).filter(|(own, _)| **own == like).map(|(_, weight)| weight).sum::<i64>()
    };

    let (good, bad) = (total(1), total(0));
    // The chances of each number of good pictures among the visits.
    let mut chances = vec![1];

    for visit in 0..visits {
        let mut next = vec![0; visit as usize + 2];

        for (added, chance) in chances.iter().enumerate() {
            let first = good + added as i64;
            let second = bad - (visit - added as i64);

            if second < 0 {
                continue;
            }

            let own = chance * power(first + second, MODULO - 2, MODULO) % MODULO;
            next[added + 1] = (next[added + 1] + own * first) % MODULO;
            next[added] = (next[added] + own * second) % MODULO;
        }

        chances = next;
    }

    let mut good_after = 0;
    let mut bad_after = 0;

    for (added, chance) in (0..).zip(&chances) {
        good_after = (good_after + chance * (good + added)) % MODULO;
        bad_after = (bad_after + chance * (bad - (visits - added)).max(0)) % MODULO;
    }

    let good_share = good_after * power(good, MODULO - 2, MODULO) % MODULO;
    let bad_share = bad_after * power(bad, MODULO - 2, MODULO) % MODULO;

    for (like, weight) in likes.iter().zip(&weights) {
        println!("{}", weight * if *like == 1 { good_share } else { bad_share } % MODULO);
    }
}
