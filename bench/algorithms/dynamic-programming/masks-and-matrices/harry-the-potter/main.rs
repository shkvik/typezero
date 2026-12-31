use shared::{read_int, read_ints};

/// The sorted sums of the parts of each set.
fn sums_of(list: &[i64]) -> Vec<Vec<i64>> {
    let mut all = vec![vec![0]];

    for mask in 1usize..1 << list.len() {
        let own = list[mask.trailing_zeros() as usize];
        let before = &all[mask & (mask - 1)];
        let mut merged = Vec::with_capacity(2 * before.len());
        let (mut first, mut second) = (0, 0);

        while first < before.len() || second < before.len() {
            let is_first =
                second == before.len() || (first < before.len() && before[first] <= before[second] + own);
            if is_first {
                merged.push(before[first]);
                first += 1;
            } else {
                merged.push(before[second] + own);
                second += 1;
            }
        }

        all.push(merged);
    }

    all
}

/// If a set can be cleared with one step less than it has numbers: two of its parts have to be near enough.
fn is_good(numbers: &[i64], mask: usize, first: &[i64], second: &[i64]) -> bool {
    let count = mask.count_ones() as i64;
    let sum: i64 =
        (0..numbers.len()).filter(|index| mask >> index & 1 == 1).map(|index| numbers[index]).sum();
    if (sum.abs() + count) % 2 == 0 {
        return false;
    }

    let needed = if sum.abs() < count { 3 } else { 1 };
    let (mut above, mut below) = (second.len(), second.len());
    let mut found = 0;

    for one in first {
        while above > 0 && 2 * (one + second[above - 1]) >= sum + count {
            above -= 1;
        }

        while below > 0 && 2 * (one + second[below - 1]) > sum - count {
            below -= 1;
        }

        found += above - below;

        if found >= needed {
            return true;
        }
    }

    false
}

fn main() {
    read_int();
    let numbers: Vec<i64> = read_ints().into_iter().filter(|number| *number != 0).collect();
    let half = numbers.len() / 2;
    let low = sums_of(&numbers[..half]);
    let high = sums_of(&numbers[half..]);
    let all = (1usize << numbers.len()) - 1;
    let mut groups = vec![0u8; all + 1];

    for mask in 1..=all {
        if groups[mask] > 0 || !is_good(&numbers, mask, &low[mask & ((1 << half) - 1)], &high[mask >> half]) {
            continue;
        }

        let rest = all ^ mask;
        let mut part = rest;

        loop {
            groups[part | mask] = groups[part | mask].max(groups[part] + 1);

            if part == 0 {
                break;
            }

            part = (part - 1) & rest;
        }
    }

    println!("{}", numbers.len() - groups[all] as usize);
}
