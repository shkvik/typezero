use shared::read_int;

fn main() {
    let numbers: Vec<f64> = (0..5).map(|_| read_int() as f64).collect();
    let (princess, dragon, delay, fixing, castle) =
        (numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    let mut bijous = 0;
    let mut place = princess * delay;

    while dragon > princess {
        place += princess * place / (dragon - princess);

        if place > castle - 1e-9 {
            break;
        }

        bijous += 1;
        place += princess * (place / dragon + fixing);
    }

    println!("{bijous}");
}
