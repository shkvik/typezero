use shared::read_pair;

fn main() {
    let (students, ratio) = read_pair();
    let diplomas = students / 2 / (ratio + 1);
    let certificates = diplomas * ratio;
    println!("{} {} {}", diplomas, certificates, students - diplomas - certificates);
}
