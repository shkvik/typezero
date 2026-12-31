use shared::read_ints;

const MODULO: i64 = 100_000_000;

fn main() {
    let numbers = read_ints();
    let [footmen, horsemen, most_foot, most_horse] = [0, 1, 2, 3].map(|index| numbers[index] as usize);
    // The lines by the numbers of men and by who stands at the end.
    let mut last_foot = vec![vec![0; horsemen + 1]; footmen + 1];
    let mut last_horse = vec![vec![0; horsemen + 1]; footmen + 1];
    last_foot[0][0] = 1;
    last_horse[0][0] = 1;

    for foot in 0..=footmen {
        for horse in 0..=horsemen {
            if foot + horse == 0 {
                continue;
            }

            let first: i64 = (1..=most_foot.min(foot)).map(|run| last_horse[foot - run][horse]).sum();
            let second: i64 = (1..=most_horse.min(horse)).map(|run| last_foot[foot][horse - run]).sum();
            last_foot[foot][horse] = first % MODULO;
            last_horse[foot][horse] = second % MODULO;
        }
    }

    println!("{}", (last_foot[footmen][horsemen] + last_horse[footmen][horsemen]) % MODULO);
}
