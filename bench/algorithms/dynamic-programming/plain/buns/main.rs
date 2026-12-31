use shared::read_ints;

fn bake(earned: &mut [i64], weight: usize, price: i64, most: i64) {
    for _ in 0..most {
        for left in (weight..earned.len()).rev() {
            earned[left] = earned[left].max(earned[left - weight] + price);
        }
    }
}

fn main() {
    let numbers = read_ints();
    let dough = numbers[0];
    let mut earned = vec![0; dough as usize + 1];
    bake(&mut earned, numbers[2] as usize, numbers[3], dough);

    for _ in 0..numbers[1] {
        let stuffing = read_ints();
        bake(&mut earned, stuffing[2] as usize, stuffing[3], stuffing[0] / stuffing[1]);
    }

    println!("{}", earned[dough as usize]);
}
