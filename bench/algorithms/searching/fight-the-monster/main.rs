use shared::read_triple;

fn main() {
    let yang = read_triple();
    let monster = read_triple();
    let price = read_triple();
    let mut best = i64::MAX;

    for attack in yang.1..=200 {
        let hit = attack - monster.2;

        if hit <= 0 {
            continue;
        }

        let seconds = (monster.0 + hit - 1) / hit;

        for defence in yang.2..=100 {
            let lost = (monster.1 - defence).max(0) * seconds;
            let health = (lost + 1 - yang.0).max(0);
            best = best.min(health * price.0 + (attack - yang.1) * price.1 + (defence - yang.2) * price.2);
        }
    }

    println!("{best}");
}
