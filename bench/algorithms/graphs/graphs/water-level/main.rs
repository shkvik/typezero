use shared::read_ints;

fn can_keep(level: i64, room: i64, time: i64, used: i64, added: i64) -> bool {
    let mut water = level;
    let mut days = time;

    if used > added {
        if water + added > room {
            water -= used;
            days -= 1;
        }

        return water >= 0 && water / (used - added) >= days;
    }

    let mut seen = vec![false; used as usize];

    loop {
        days -= water / used;
        water %= used;

        if days <= 0 || seen[water as usize] {
            return true;
        }
        if water + added > room {
            return false;
        }

        seen[water as usize] = true;
        water += added;
    }
}

fn main() {
    let limits = read_ints();
    let [start, low, high, time, used, added] = limits[..] else { return };
    let is_kept = can_keep(start - low, high - low, time, used, added);
    println!("{}", if is_kept { "Yes" } else { "No" });
}
